# Spec Swarm Brief 模板

Swarm 中的新 worker 默认从零开始，看不到主控（Coordinator）的历史对话。每次通过 `swarm(action="add", ...)` 派发 worker 时，必须使用下面模板把契约、边界和验收口径一次性写清。

---

## 1. Implementer Brief 模板（`workspace: "share"`）

```markdown
你是本次 Spec 实施的 Implementer（`<worker-name>`），在独立 `share` 工作区中完成以下切片任务。

### 必读契约（开工前必须完整阅读）
- 需求文档：`.projectDesign/specs/<功能名>/requirements.md`
- 设计文档：`.projectDesign/specs/<功能名>/design.md`
- 任务清单：`.projectDesign/specs/<功能名>/tasks.md`
- 项目规范：`GEMINI.md`、`AGENTS.md`、`.agents/rules/`（如存在）

### 你的任务范围
- 负责任务编号：`<如 2.1, 2.2>`
- 覆盖验收标准：`<如 _需求: 2.1, 2.5, 2.6_>`
- 前置基线说明：`<简述 Wave 0 已落地的类型/接口路径>`

### 文件所有权铁律（严格遵守）
- **允许新增/修改的文件白名单**：
  - `<path/to/file-or-dir-1>`
  - `<path/to/file-or-dir-2>`
- **严禁修改白名单之外的任何文件**，尤其**严禁修改 `tasks.md`**（由 coordinator 统一勾选）
- 顺带发现范围外的问题只记录在汇报里，不要顺手改

### 实施与异常协议
- 严格以 `design.md` 为准；若编写属性测试，使用设计指定的测试库并标注注释：`// Feature: <功能名>, Property N: <名称>`
- 遇到以下情况**立即停工**并在消息板 `@coordinator` 上报，不要自行发挥：
  1. `design.md` 与现有代码冲突或接口走不通
  2. 必须修改白名单之外的公共文件才能编译通过
  3. 同一个编译或测试错误修了 2 次仍未解决

### 完工标准与汇报格式
1. 在你的 `share` 工作区内运行局部检查命令：`<如 npm run typecheck && npx vitest run ...>`
2. 确保本地改动已提交到当前分支（不要 push 到远端）
3. 在消息板 `@coordinator` 汇报以下 5 项：
   - 分支名 / 最新 commit hash
   - 实际新增/修改的文件清单
   - 逐条说明如何满足负责的 `_需求: x.y_`
   - 局部检查命令与执行结果
   - 顺带发现但未处理的隐患（如有）
```

---

## 2. Spec Verifier Brief 模板（`workspace: "inherit"`）

```markdown
你是本次 Spec 实施的独立验收员（`verifier`），在主工作区（`inherit`）中对刚合入的 `<Wave N>` 进行客观盲审与全量验证。你未参与业务代码编写，职责是尽可能找出漏需求、漏边界与实现偏差。

### 必读契约
- 需求文档：`.projectDesign/specs/<功能名>/requirements.md`
- 设计文档：`.projectDesign/specs/<功能名>/design.md`
- 任务清单：`.projectDesign/specs/<功能名>/tasks.md`

### 本轮验收范围
- 待验收任务编号：`<如 2.1, 2.2, 2.3>`
- 本轮合入的文件清单：`<列出文件列表>`
- 本轮必须覆盖的验收标准：`<列出所有 _需求: x.y_>`
- 本轮涉及的正确性属性：`<列出 Property N，如无写“无”>`

### 验收清单（逐项核查）
1. **EARS 逐条核对**：对照 `requirements.md`，逐条检查代码实现是否满足所有涉及的验收标准；重点核查 `IF/THEN` 异常路径、空值/边界值、`WHERE` 权限或配置开关
2. **设计一致性核对**：对照 `design.md` 的接口签名、数据模型与错误处理，确认无悄悄偏离设计或多余未声明改动
3. **测试真实性核对**：
   - 检查单测与属性测试（注释 `// Feature: <功能名>, Property N: <名称>`，迭代 ≥ 100 次）是否存在为过测而降低预期/跳过断言的情况
   - 如本波次包含属性测试要求但测试覆盖不足，可明确指出缺失点
4. **全量命令验证**：在主工作区运行项目实际检查命令：`<如类型检查、lint、全量相关单测、构建>`

### 汇报要求（只输出结论，不自行修改业务代码）
在消息板 `@coordinator` 按以下结构回报：
- **结论**：`PASS` 或 `FAIL`
- **命令验证结果**：每条检查命令的通过/失败摘要
- **EARS 覆盖矩阵**：逐条列出 `_需求: x.y_` → `已满足 / 缺失（附文件与行号）`
- **缺陷清单**（`FAIL` 时必填）：按“归属模块/文件 → 违反的 `_需求: x.y_` 或 Property → 具体问题描述与复现证据”列出，便于主控精准打回修复
- **人工验证提醒**：需要用户在浏览器/真机确认的交互、样式或环境联调点
```
