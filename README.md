# Spec + Swarm Skills（规格驱动开发 × 多智能体波次并行）

本目录打包了完整升级后的 **Kiro 风格 Spec Skills + Swarm 波次并行执行套件**，支持在家中与办公环境之间零重新配置、一键迁移复用。

---

## 一、目录结构

```text
spec-swarm-skills/
├── README.md                    # 本使用与部署指南
├── install.ps1                  # Windows 一键安装到全局目录（含自动备份）
├── install.sh                   # macOS / Linux 一键安装到全局目录（含自动备份）
└── skills/                      # 6 个即拷即用的 Skill 目录
    ├── spec/                    # 入口：查看进度与智能分流推荐
    │   ├── SKILL.md
    │   └── conventions.md
    ├── spec-requirements/       # 第 1 步：需求文档（用户故事 + EARS 验收标准）
    │   ├── SKILL.md
    │   └── requirements-guide.md
    ├── spec-design/             # 第 2 步：设计文档（架构、接口、文件变更清单、正确性属性）
    │   ├── SKILL.md
    │   └── design-guide.md
    ├── spec-tasks/              # 第 3 步：任务清单（支持 Wave 并行波次与文件所有权）
    │   ├── SKILL.md
    │   └── tasks-guide.md
    ├── spec-run/                # 第 4 步（串行版）：逐个执行叶子任务
    │   └── SKILL.md
    └── spec-swarm/              # 第 4 步（并行版）：Swarm 波次并行 + 独立 Spec 验收
        ├── SKILL.md
        └── brief-templates.md
```

---

## 二、在 Gemini / Antigravity 中的放置目录

Antigravity（Gemini Agent）会自动扫描以下两个层级的目录加载 Skill（每个 Skill 必须满足 `<skills目录>/<skill名称>/SKILL.md` 结构）：

### 方案 A：全局安装（推荐，一次安装，本机所有项目通用）

将 `skills/` 下的 6 个子文件夹（`spec`、`spec-requirements`、`spec-design`、`spec-tasks`、`spec-run`、`spec-swarm`）复制到全局配置目录：

| 操作系统 | 全局 Skill 放置目录 |
|---|---|
| **Windows** | `C:\Users\<你的用户名>\.gemini\config\skills\`（即 `%USERPROFILE%\.gemini\config\skills\`） |
| **macOS / Linux** | `~/.gemini/config/skills/` |

#### 一键安装命令（推荐，自动备份已有旧版 `spec*`）

- **Windows（PowerShell）**：
  ```powershell
  cd spec-swarm-skills
  .\install.ps1
  ```
- **macOS / Linux（Terminal）**：
  ```bash
  cd spec-swarm-skills
  bash ./install.sh
  ```

> ⚠️ **注意**：如果你手动备份旧版 Skill，请把备份放在 `skills/` 目录**之外**（例如 `~/.gemini/config/skills-backup/`），否则 Antigravity 会扫描到备份里的 `SKILL.md` 造成重复加载。内置安装脚本已自动遵循此规则。

---

### 方案 B：项目级放置

如果你想让某个具体仓库在任何电脑上拉取后自动生效（无需在每台电脑单独安装全局配置），直接将 `skills/` 复制到目标业务项目的 `.agents/` 目录下并提交到 Git：

```text
<你的业务项目根目录>/
└── .agents/
    └── skills/
        ├── spec/
        ├── spec-requirements/
        ├── spec-design/
        ├── spec-tasks/
        ├── spec-run/
        └── spec-swarm/
```

- 除 `.agents/skills/` 外，Antigravity 也兼容 `.agent/skills/`、`_agents/skills/`、`_agent/skills/`。
- **加载优先级**：**项目级 `.agents/skills/` > 全局 `~/.gemini/config/skills/`**。如果同一台电脑两处都有同名 Skill，项目级会优先覆盖全局版本。

---

## 三、在 Gemini / Antigravity 中如何使用

Antigravity 采用**按需渐进加载（Progressive Disclosure）**：只要把 Skill 放进上述目录，Agent 会自动读取每个 Skill 的 `name` 和 `description`，当你直接提到对应 Skill 名称、斜杠命令或描述对应场景时自动触发。

### 完整工作流（4 步走）

所有 Spec 文档会自动生成在目标业务项目的 `.projectDesign/specs/<功能名>/` 目录下：
```text
.projectDesign/specs/<feature-name>/
├── requirements.md   # 需求（EARS 验收标准）
├── design.md         # 设计（架构、接口、文件变更清单、正确性属性）
└── tasks.md          # 任务清单（含可选 Wave 并行波次）
```

#### 第 0 步：查看当前项目所有 Spec 进度（随时可用）
```text
spec
```
或查看指定功能进度：
```text
spec order-approval
```

#### 第 1 步：编写需求文档（推荐强模型，如 Argon）
```text
spec-requirements order-approval 新增订单多级审批流程，支持金额阈值分流、驳回重提与审批日志
```
审阅 `.projectDesign/specs/order-approval/requirements.md` 后：
- 需要修改：`spec-requirements order-approval 补充超过 10 万需财务总监会签的验收标准`
- 确认无误：直接进入第 2 步

#### 第 2 步：编写技术设计（推荐强模型，如 Argon）
```text
spec-design order-approval
```
- 如涉及跨前后端/数据库的大型改造，该阶段会自动用只读 `research` subagent 并行调研现有代码，再汇总成统一架构的 `design.md`。
- 审阅修改：`spec-design order-approval 审批状态枚举改用后端已有的 ApprovalStatus`

#### 第 3 步：拆解任务清单（推荐高性价比模型，如 Hydrogen）
```text
spec-tasks order-approval
```
- **小功能（< 6 个非可选叶子任务）**：保持简洁的线性任务清单。
- **中大型可拆分功能（≥ 6 个叶子任务）**：自动按依赖和文件互斥规则标注：
  - `[Wave 0 - 串行基座]`：类型、数据模型、公共契约、测试基础设施
  - `[Wave N - 可并行]` + `[files: ...]`：互不冲突的模块切片
  - `[Wave M - 串行集成]`：主页面/路由装配与收尾

#### 第 4 步：执行实现（按规模二选一）

##### 模式 1：串行逐个执行 — `spec-run`（适合小功能或精细把控）
```text
spec-run order-approval
```
也可点名执行某个任务或分组：
```text
spec-run order-approval 2.1
spec-run order-approval 2
```
每做完一个叶子任务会验证并勾选 `[x]`，然后停下等你回复 `继续`。

##### 模式 2：Swarm 波次并行 + 独立验收 — `spec-swarm`（适合中大型功能）
在对话中输入 `/swarm` 开启 Swarm 模式，然后执行：
```text
/swarm 使用 spec-swarm 执行 order-approval
```
（或者在新对话里直接说：`用 spec-swarm 执行 order-approval`）

也可以指定只跑某一个 Wave：
```text
/swarm 使用 spec-swarm 执行 order-approval Wave 1
```

---

## 四、`spec-swarm` 协同机制速览

使用 `spec-swarm` 时，当前对话自动担任 **Coordinator（主控）**，按以下防冲突闭环推进：

```text
[Coordinator] Wave 0 串行基座落地并本地提交
       │
       ▼
[Parallel Implementers (2~4个, workspace: share)]
  ├── impl-backend    (仅改 server/...，严禁改 tasks.md)
  ├── impl-upload-ui  (仅改 src/components/A/...，严禁改 tasks.md)
  └── impl-list-ui    (仅改 src/components/B/...，严禁改 tasks.md)
       │
       ▼  全部完成并回报
[Coordinator] 将各 share 分支合入主工作区
       │
       ▼
[Spec Verifier (独立验收员, workspace: inherit, 盲审)]
  ├── 逐条核对 EARS 验收标准（含 IF/THEN 异常、WHERE 权限）
  ├── 核查正确性属性与属性测试（防偷懒改断言）
  └── 运行全量 lint / typecheck / test / build
       │
       ├── FAIL ──▶ 按文件打回对应 Implementer 修复（同一问题最多 2 轮，超限停下问人）
       └── PASS ──▶ Coordinator 清理本波次 worker → 统一勾选 tasks.md → 检查点停下等你确认
```

### 内置 5 条防踩坑铁律
1. **基线先提交**：Wave 0 落盘提交后再开 `share` worker，确保所有并行副本都能拿到最新类型与契约。
2. **文件白名单互斥**：同一 Wave 内任何两个并行 worker 绝不修改同一个文件。
3. **`tasks.md` 单一写入者**：只有 Coordinator 能勾选 `[x]`，彻底杜绝并发改清单冲突。
4. **合入优先再 `kill`**：必须在代码确认合入主工作区之后才销毁 `share` worker，防止丢失工作副本。
5. **保留人工检查点**：每个 Wave 通过独立验收后仍会在检查点停下汇报，你回复 `继续` 再推进下一波次。

---

## 五、常见问题（FAQ）

1. **安装后在对话里没看到 `spec-swarm`？**
   - 确认目录路径为 `<skills目录>/spec-swarm/SKILL.md`（不能多套一层 `skills/skills/`）。
   - 关闭当前旧会话，**开启一个新对话**重新加载 skill 列表。
2. **Windows / macOS 混用（比如公司 Windows、家里 Mac）有没有兼容性问题？**
   - 全部 Skill 文档均为纯 Markdown + UTF-8，完全跨平台；只需要 Windows 用 `install.ps1`、Mac 用 `install.sh` 即可。
3. **之前已经写好的旧版 `tasks.md`（没有 `[Wave ...]` 标注）能直接跑 `spec-swarm` 吗？**
   - 可以。`spec-swarm` 兼容旧版线性 `tasks.md`，Coordinator 会自动对照 `design.md` 的「文件变更清单」动态划分 Wave，并在开工前展示波次表给你确认。
4. **怎么回滚到旧版？**
   - `install.ps1` / `install.sh` 每次覆盖安装前都会自动备份到 `~/.gemini/config/skills-backup/spec-<时间戳>/`，拷贝回 `~/.gemini/config/skills/` 即可还原。
