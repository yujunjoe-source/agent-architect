<div align="center">

# 👑 Agent Architect (`/architect`)

### 模型无关的多 Agent 首席架构师编排 Skill · 30 秒可视化配置你自己的 AI 开发团队

[![Interactive Configurator](https://img.shields.io/badge/Visual%20Configurator-Open%20Web%20UI-528bff?style=for-the-badge)](https://yujunjoe-source.github.io/agent-architect/)
[![Model Agnostic](https://img.shields.io/badge/Works%20With-Claude%20%7C%20Codex%20%7C%20GLM%20%7C%20DeepSeek%20%7C%20Gemini-9e77ed?style=for-the-badge)](https://yujunjoe-source.github.io/agent-architect/)
[![License: MIT](https://img.shields.io/badge/License-MIT-32d583?style=for-the-badge)](./LICENSE)

**不管你用 Claude Code、Codex、GLM、DeepSeek、Qwen、Cursor 还是 Antigravity — 点几下鼠标就能套用这套生产级多模型编排方法论**

[🎛️ 30 秒在线可视化配置器](https://yujunjoe-source.github.io/agent-architect/) · [🚀 快速安装](#-二30-秒快速上手小白友好) · [🧠 核心方法论](#-一为什么单-agent-写大项目总翻车) · [🌉 搭配 Gemini Desktop Bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)

</div>

---

> **一句话说人话**：单个 AI 写大项目容易**上下文爆炸、自己写自己审看不出 Bug、或者把昂贵主力模型额度瞬间烧光**。`Agent Architect` 把你的 AI 团队拆成 **「首席架构师 + 并行多 Worker + 异构跨模型 QA」**，并且**彻底解耦了具体模型厂商**——你手头有什么订阅（Claude / Codex / GLM / DeepSeek / Qwen / Gemini），打开网页点选几下就能生成一套专属于你的 `/architect` Skill！
>
> **English TL;DR**: A portable, vendor-agnostic **Chief Architect** multi-agent orchestration playbook (`/architect`) with a **zero-dependency visual web configurator**. Decouples orchestration discipline (parallel disjoint write-locks, heterogeneous cross-model QA, 3-way debate, objective anti-hallucination acceptance, context handoff) from your specific model roster (`roster.md`).

---

## ✦ 一、为什么单 Agent 写大项目总翻车？`Agent Architect` 怎么解？

```mermaid
flowchart TD
    U["👤 用户<br/>(定方向 / 品味 / 随时 Walk-in)"] --> C["👑 首席架构师 (ORCHESTRATOR)<br/>只做决策、拆单、读摘要、签收"]
    C -->|"写锁隔离 · 同轮并行"| W1["🛠️ 主力编码 (CODER_PRIMARY)<br/>Claude / Codex / GLM"]
    C -->|"低成本分流 · 独立写锁"| W2["⚡ 轻量编码 (CODER_LIGHT)<br/>DeepSeek / GLM Flash / Mini"]
    C -->|"异步卸载重活 (可选)"| W3["🌉 后台 MCP (HEAVY_ASYNC_MCP)<br/>gemini-desktop-bridge"]
    W1 & W2 -->|"强制不同厂商盲测"| QA["🔍 异构 QA (QA_HETEROGENEOUS)<br/>谁写，另一家模型审"]
    QA -->|"<=10行精炼回执"| C
```

1. **完全可移植，不绑死任何一家厂商**：`SKILL.md` 只定义标准角色槽位（`ORCHESTRATOR` / `CODER_PRIMARY` / `CODER_LIGHT` / `QA_HETEROGENEOUS` / `HEAVY_ASYNC_MCP`），具体用 Claude、Codex、GLM、DeepSeek 还是 Qwen 全部写在独立的 `roster.md` 里。
2. **「谁写，另一家审」异构交叉互审**：强制 QA 使用与主力编码不同厂商的模型，彻底消除单模型自我评审的共同盲区。
3. **并行写锁 + 越界拦截**：无依赖任务同轮并行派出，每路明确「允许修改 / 严禁触碰」清单，收口必跑 `git diff --name-only` 核查越界。
4. **双通道交卷（大项目模式）**：领域总监向首席交 ≤10 行压缩技术回执省主控上下文，同时在自己对话给老板留“说人话三段式”（干成了什么 / 还有啥坑 / 怎么直接插手）。
5. **客观反幻觉验收**：拒绝“感觉不错”式放行——视觉必须看真实浏览器截图或接触表，生产必须验构建、单测、实时端口 200 与 0 控制台报错。

---

## ✦ 二、30 秒快速上手（小白友好）

### 方式 A：在线可视化配置器（最傻瓜，推荐！）
1. 打开 👉 **[Agent Architect 在线可视化配置器](https://yujunjoe-source.github.io/agent-architect/)**
2. 点选一套最接近你手头工具的套餐（全能顶配 / Claude 党组合 / 国产高性价比 / 极简双模型入门），或自由微调每个槽位的模型；
3. 点击 **「一键复制一行终端安装命令」**，粘贴到终端回车——10 秒自动装进 Antigravity / Claude Code / Codex / Cursor！

### 方式 B：本地自动探测安装
```sh
git clone https://github.com/yujunjoe-source/agent-architect.git
cd agent-architect
chmod +x setup.sh
./setup.sh
```
脚本会自动扫描你电脑上已安装的 `agy`、`claude`、`codex`、`opencode` 与 `gemini-desktop-bridge`，安全备份已有配置并完成安装。

---

## ✦ 三、推荐生态组合：搭配 `Gemini Desktop Bridge`

如果你同时拥有 Google AI Pro / Gemini Desktop，强烈推荐搭配同系列开源项目 **[gemini-desktop-bridge](https://github.com/yujunjoe-source/gemini-desktop-bridge)**：
- **Agent Architect（大脑）**：负责拆单、并行编码、异构互审与集成签收；
- **Gemini Desktop Bridge（重活外挂）**：把 Deep Research 万字调研、批量多 PDF 交叉核算、完整代码库只读盲审、2048×2048 高清生图全部静默卸载到你已登录的官方 Gemini Desktop 客户端，让两边订阅权益都真正用起来！

---

## ✦ 四、目录结构

```text
agent-architect/
├── SKILL.md                          # 通用模型无关编排内核（首席架构师协议）
├── roster.example.md                 # 角色槽位 -> 个人模型映射模板
├── references/
│   └── acceptance-and-cli.md         # 安全 CLI 派工模板与反幻觉验收铁律
├── docs/
│   └── index.html                    # 零依赖在线可视化配置器 & 官网（GitHub Pages）
├── setup.sh                          # 本地自动扫描 CLI 一键安装脚本
└── LICENSE                           # MIT
```

---

<div align="center">
MIT License © 2026 · Built for real-world multi-agent engineering
</div>
