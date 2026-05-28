# 🦞 AI CFO Agent

> 初创公司虚拟财务总监 — 一个 Agent 搞定记账、项目核算、决策支持、税务筹划

## 这是什么

一个遵循 OpenClaw 技能规范的 **CFO Agent 技能**，让任意 AI Agent 读取后自动成为你初创公司的虚拟财务总监。

### 核心能力

| 能力 | 说明 |
|:----:|------|
| **📝 日常记账** | 自然语言描述交易 → Agent 自动判断借贷科目 → 生成凭证 |
| **📊 项目核算** | 单项目独立 P&L、成本超支预警、回款监控、项目排名 |
| **🧠 决策支持** | 8 种决策模型：定价/投标/扩招/采购/垫资/融资/降本/投资 |
| **💰 税务筹划** | 小微企业所得税优惠、小规模增值税减免、研发加计扣除 |
| **📅 自动报告** | 周经营简报、月经营月报，自动输出 |
| **🔍 审计追溯** | 每一笔操作记录到 audit_log，不可篡改 |

### 设计原则

- **单 Agent 架构**：一个 Agent 打包全部业务，适合业务量不大的初创公司
- **无外部集成**：所有数据通过自然语言人工输入，无需对接银行/金税等外部系统
- **本地数据主权**：SQLite 存储，数据完全自己掌控
- **任意 LLM 兼容**：Claude / DeepSeek / GPT-4o，本地模型也支持

---

## 快速开始

### 方式一：直接加载 skill 文件

```bash
# OpenClaw 环境加载
openclaw skill install cfo-agent.skill

# 或者手动解压
unzip cfo-agent.skill -d ./cfo-agent
```

### 方式二：从源码初始化

```bash
git clone https://github.com/zhaoweisenxjtu/cfo-agent.git
cd cfo-agent/cfo-agent

# 一键创建数据库
bash scripts/init_cfo.sh /data/cfo_agent.db

# 将 SKILL.md 设为 Agent 的 System Prompt
```

### 初始化后

Agent 自动完成：
1. ✅ 创建 16 张数据库表
2. ✅ 导入 50 个标准会计科目
3. ✅ 写入默认记忆（税务节点、预警阈值）
4. ⚠️ 等待你补充公司基本信息

然后就可以对话了：

```
你：今天进账 10 万，智慧园区项目首付款
Agent：✅ 已记账 借:银行存款 100,000 | 贷:主营业务收入 100,000

你：看看这个月利润
Agent：📊 5月利润表 ...
```

---

## 数据库架构

16 张表覆盖企业财务全链路：

```
journal_entries ──→ journal_entry_lines (复式记账)
     ├── project_id → projects → project_costs / project_revenues
     ├── bank_transactions (银行流水对账)
     └── invoices (应收/应付发票)

tax_records / budgets / cash_flow_forecasts (税务/预算/现金流)
decision_analyses → decision_scenarios (决策档案)
agent_memory (Agent 长期记忆)
audit_log (不可篡改审计日志)
```

完整 DDL 见 `cfo-agent/references/schema.sql`。

---

## 技能结构

```
cfo-agent/
├── SKILL.md                          # 技能入口 (System Prompt)
├── scripts/
│   └── init_cfo.sh                   # 一键初始化脚本
└── references/
    ├── init_guide.md                 # 完整初始化指引
    ├── schema.sql                    # 数据库 DDL (16 表)
    ├── chart_of_accounts.sql         # 标准科目表 (50 科目)
    ├── memory_init.sql               # 默认记忆数据
    └── decision_framework.md         # 决策分析框架 (8 模型)
```

---

## 项目背景

专为初创公司设计。创始人不需要懂会计、不需要请全职财务总监，只需通过自然语言跟 Agent 对话，就能获得完整的财务管理 + 决策支持。AI 负责算账，创始人负责拍板。

**Built with 🦞 by zhaoweisenxjtu**
