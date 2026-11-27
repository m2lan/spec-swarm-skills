---
name: spec
description: 规格驱动开发（Kiro 风格 spec）的入口：查看 .projectDesign/specs/ 下各 spec 的进度，告诉用户下一步该运行哪个步骤；本身不写文档。一个 spec 分四步，对应五个 skill：spec-requirements（需求，EARS 验收标准）、spec-design（设计，含正确性属性）、spec-tasks（任务清单，支持并行波次）、spec-run（串行逐个执行）和 spec-swarm（Swarm 波次并行执行 + 独立 Spec 验收）。当用户要为新功能、页面改版或较大改动梳理需求、写需求文档/设计方案/实施计划/任务清单，提到 spec、验收标准、EARS，或想查看、继续某个 spec 时使用；即使没说“spec”，只要是在写代码之前系统地梳理需求和方案，也应使用。简单修改或修 bug 不需要走 spec。
---

# Spec：进度与下一步

根据用户在当前对话中的请求（功能名或需求描述）判断进度。

这个 skill 只看进度、给出下一步建议，不写文档，不改代码。

## 四个阶段

| 阶段 | Skill / 指令 | 推荐模型 | 产出 |
|---|---|---|---|
| 需求 | `spec-requirements <功能名> [描述或修改意见]` | Argon | requirements.md |
| 设计 | `spec-design <功能名> [修改意见]` | Argon | design.md |
| 任务 | `spec-tasks <功能名> [修改意见]` | Hydrogen | tasks.md |
| 执行（串行） | `spec-run <功能名> [任务编号]` | Hydrogen | 改代码、逐个勾选任务 |
| 执行（并行） | `spec-swarm <功能名> [Wave 编号]`（建议在 `/swarm` 中） | Argon 主控/验收 + Hydrogen 实现 | 波次并行改代码 + 独立 EARS 验收 |

拆成四个阶段是为了每一步都在一轮内专注完成：审阅后的修改意见带在指令后面再跑一次，进入下一阶段就是确认上一份文档。

## 要做的事

spec 目录是项目根目录下的 `.projectDesign/specs/<feature-name>/`，命名规则见 `./conventions.md`。

- 给了功能名：按下表判断这个 spec 的状态，告诉用户下一步命令
- 没给：列出 `.projectDesign/specs/` 下所有 spec 的状态，一行一个
- 一个 spec 都没有，或用户在对话里描述了一个新功能：给出可以直接复制的 `/spec-requirements <功能名> <描述>`，功能名起一个简短的 kebab-case 英文名，描述用用户说过的话

| 已有文件 | 状态 | 下一步 |
|---|---|---|
| 没有目录 | 未开始 | `/spec-requirements <功能名> <描述>` |
| requirements.md | 需求已写 | 审阅后 `/spec-design <功能名>`；要改就 `/spec-requirements <功能名> <意见>` |
| + design.md | 设计已写 | 审阅后 `/spec-tasks <功能名>`；要改就 `/spec-design <功能名> <意见>` |
| + tasks.md | 任务已列 | 按规模选 `spec-run <功能名>` 或 `/swarm` + `spec-swarm <功能名>`；要改就 `/spec-tasks <功能名> <意见>` |

三份文档齐全时，数 tasks.md 里的叶子任务（子任务，或没有子任务的顶层任务）：已完成 `- [x]` / 总数，可选任务（带 `*`）单独说明，并指出下一个未完成的非可选任务（或下一个未完成的 Wave）：

- 剩余非可选叶子任务 **< 6 个**，或 `tasks.md` 无 `[Wave ... - 可并行]` 标注：推荐 `spec-run <功能名>`
- 剩余非可选叶子任务 **≥ 6 个**，或 `tasks.md` 含有 `[Wave ... - 可并行]` 标注：推荐在 `/swarm` 会话中运行 `spec-swarm <功能名>`（提速 + 独立验收），同时附注 `spec-run <功能名>` 作为稳健串行备选