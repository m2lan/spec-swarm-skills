---
name: spec-swarm
description: 使用 Swarm 波次并行执行 .projectDesign/specs/<功能名>/tasks.md：当前会话作为主控（Coordinator）按 Wave 编排并独占合入权与 tasks.md 写入权，Implementer 在 share 工作区并行编码，独立 Spec Verifier 对照 EARS 验收标准与正确性属性盲审验收，每到检查点停下汇报。适合中大型、多模块可并行的 spec。
model: argon
---

# Spec Swarm：波次并行执行与独立验收

根据用户在当前对话中的请求（功能名和可选的 Wave 编号或任务范围）执行。

本 skill 显式使用 `swarm` 工具进行多 Agent 协同：用已定稿的三份 spec 文档作为共享契约，把可并行的编码切片交给隔离工作区的实现者并行完成，再由独立验收员对照 EARS 与正确性属性盲审把关，解决长任务串行慢、上下文衰减与自写自测盲区。

## 1. 启动前检查与适用判断

spec 目录是项目根目录下的 `.projectDesign/specs/<feature-name>/`。第一个参数是功能名，第二个参数（可选）是目标 Wave 编号（如 `Wave 1` 或 `2`）或连续执行指令。

- 没给功能名：列出 `.projectDesign/specs/` 下各 spec 的进度，问用户执行哪个
- 三份文档（`requirements.md`、`design.md`、`tasks.md`）不全：停下，说明缺哪份，提示先用 `spec <功能名>` 补齐
- 完整通读 `requirements.md`、`design.md`、`tasks.md` 及项目规范（`GEMINI.md`、`AGENTS.md`、`.agents/rules/`，如有 `CLAUDE.md` 一并参考）
- **规模判断**：若剩余非可选叶子任务 **< 4 个**，或全部改动集中在同一组文件无法并行，提醒用户直接用 `spec-run <功能名>` 更快更省；仅在用户坚持（例如希望引入独立 Verifier）时继续
- **Git 工作区基线检查**：在启动任何 `workspace: "share"` worker 前，检查 `git status`。因为 `share` 工作区基于当前仓库提交创建，未提交的改动（尤其是 Wave 0 基座）必须先落盘/提交到一个干净基线，避免 worker 看不到前置类型或合并时污染工作区
- **初始化 Swarm**：
  - 调用 `swarm(action="title", title="Spec: <功能名>")` 命名本次 Swarm
  - 如需为 Implementer 指定高性价比编码模型（如 Hydrogen / Flash 档），先调用 `swarm(action="models")` 查看可用模型名；不指定 `model` 时默认继承主控模型（Verifier 建议保持强模型）

## 2. 黄金三角色与铁律

本流程固定使用 3 类角色，避免过多角色制造沟通噪音：

### 1) Coordinator（当前主控，强模型）
- 统筹波次拆解、派发任务、审核设计冲突、合入代码
- **唯一有权修改 `tasks.md` 复选框**的角色（严禁 Worker 改 `tasks.md`，杜绝并发写冲突）
- **唯一有权合并各 `share` worker 改动**并向用户做检查点汇报
- **合入优先铁律**：必须在把某个 `share` worker 的分支/提交完整合入主工作区并核验无遗漏**之后**，才能对该 worker 执行 `swarm(action="kill")`（`kill` 会永久删除其工作副本）

### 2) Implementer Workers（实现者 2–4 个，`workspace: "share"`，高性价比编码模型）
- 按模块命名（小写字母/数字/连字符，如 `impl-backend`、`impl-upload-ui`、`impl-list-ui`，符合 swarm 命名规范）
- 每个 Worker 仅负责同一 Wave 内**文件白名单完全互斥**的任务切片
- **严禁越界修改白名单之外的文件**，严禁修改 `tasks.md`
- **设计冲突立即停工**：发现 `design.md` 与现有代码对不上、接口走不通、或同一个测试/编译错误修两次仍不好时，严禁私自改设计或改测试预期，立即在消息板 `@coordinator` 上报停工

### 3) Spec Verifier（独立验收员 1 个，`workspace: "inherit"`，强模型）
- **盲审原则**：不参与业务代码编写，在当前 Wave 合入主工作区后启动（或复验）
- 拿着 `requirements.md` + `design.md` + `tasks.md` 对照主工作区代码做客观验收：
  1. 逐条核对本 Wave 涉及的每条 EARS 验收标准（重点排查 `IF/THEN` 异常路径、`WHERE` 权限/条件分支、数值边界）
  2. 核对 `design.md` 中的「正确性属性（Correctness Properties）」与对应属性测试（标注 `// Feature: <功能名>, Property N: <名称>`，不少于 100 次迭代），确认无人为削弱断言或改坏预期
  3. 运行全量类型检查、lint、单元测试与构建
- 只输出结构化结论：`PASS` 或 `FAIL`（附具体文件路径、违反的 `_需求: x.y_` 或 Property 编号、失败输出与复现点）

## 3. 波次执行主循环

开工前先读 `./brief-templates.md`，按其中的模板构造每次派发的 `brief`（每个新 worker 都是干净上下文，看不到主控历史，因此 `brief` 必须自包含）。

### Step A：确定波次计划
- 若 `tasks.md` 已标注 `[Wave ...]` 与 `[files: ...]`，直接按标注执行
- 若 `tasks.md` 为旧版线性格式，由主控根据 `design.md` 的「文件变更清单」动态分组：
  - 类型/数据模型/公共契约/测试基建 → **Wave 0（串行基座）**
  - 文件集合完全互斥的同层实现子任务 → **Wave 1..N（并行波次）**
  - 页面装配、路由注册、跨模块联调 → **串行集成波次**
- 开工前用一张简短波次表向用户说明本次执行计划（波次、任务编号、worker 名称、文件白名单），然后直接启动第一个待执行波次

### Step B：Wave 0（串行基座）
- 若存在未完成的 Wave 0 串行基座任务，由主控直接在主工作区完成并跑通基础类型检查/构建
- 完成后将基座改动做一次清晰的本地提交（不推送远端），确保下游 `share` worker 都能直接继承到最新类型、接口与测试配置

### Step C：Wave N（并行实现）
- 再次核对本波次所有子任务的 `[files: ...]` **严格互斥**；同一波次并发 Implementer 建议控制在 **2–4 个**
- 按 `./brief-templates.md` 中的 Implementer 模板，用 `swarm(action="add", name=..., workspace="share", ...)` 并行派发各切片
- **不要轮询**：派发后结束本轮或处理主控自身准备工作，等待各 worker 在消息板汇报完成（系统会自动唤醒）
- 若有 worker 上报设计缺口或阻塞：主控评估是否属于真实设计缺陷——若需改 `design.md`，暂停受影响的下游任务并向用户说明，待用户确认更新设计后再继续

### Step D：合入主工作区（Landing）
- 本波次所有 Implementer 均汇报完成后，主控按依赖顺序逐个将各 worker 分支/提交合入主工作区
- 确认所有白名单文件已完整落盘、无越界改动、无遗留合并冲突

### Step E：独立 Spec 验收（Verification Gate）
- 按 `./brief-templates.md` 中的 Spec Verifier 模板，派发（或唤醒已有）`verifier`（`workspace: "inherit"`）对当前主工作区进行全量验收
- **若返回 `FAIL`**：
  - 主控将缺陷按文件归属分发回对应 Implementer（或在主工作区定向修复极小集成问题），修完后重新合入并请 `verifier` 复验
  - **返工熔断**：同一问题连续返工 **2 轮** 仍未 `PASS` 时，立即停止重试，将现状与失败证据汇总交给用户决策
- **若返回 `PASS`**：
  - 确认本波次所有 `share` worker 的有效改动均已合入后，调用 `swarm(action="kill")` 清理已完成的 Implementer 释放工作副本
  - 主控统一更新 `tasks.md`：将本波次通过验收的叶子任务改为 `- [x]`（可选任务为 `- [x]*`）；分组任务待其下所有非可选子任务均完成后再勾选。**只改复选框，不改任务文字**

### Step F：检查点停下汇报（人工安全阀）
- 每到达一个检查点任务（或完成用户指定的 Wave）时，**停下并向用户汇报**：
  1. 本波次完成的任务编号与合入的文件清单
  2. Spec Verifier 验收结果（通过的 `_需求: x.y_`、属性测试与全量检查命令输出摘要）
  3. 需要用户人工验证的点（视觉、交互、真实环境联调）以及顺带发现但未处理的问题
  4. 下一个待执行的 Wave / 任务预览，等待用户回复“继续”再推进下一波次
- 若用户明确要求“连续执行全部非可选任务”，可跳过中间停顿连续推进波次，但遇到 `FAIL` 超过返工上限、设计冲突或最终检查点时仍必须停下

## 4. 收尾与清理

- 全部非可选任务通过最终检查点后，检查 `swarm(action="status")`，确认所有改动都已安全落入主工作区后，`kill` 剩余的所有 worker（含 `verifier`）
- 告知用户所有非可选任务已完成，列出剩余未执行的可选任务（带 `*`）
- 遵循 `../spec/conventions.md`，不额外生成总结、报告类文档
