#!/bin/bash
# AI CFO Agent — 一键初始化脚本
# 用法: bash init_cfo.sh [数据库路径]

DB_PATH="${1:-/data/cfo_agent.db}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

echo "🔧 AI CFO Agent 初始化开始..."
echo "数据库路径: ${DB_PATH}"
echo ""

# 1. 创建数据库目录
mkdir -p "$(dirname "${DB_PATH}")"

# 2. 执行 DDL
echo "📦 [1/4] 创建数据库表结构..."
sqlite3 "${DB_PATH}" < "${SCRIPT_DIR}/cfo_schema.sql" 2>&1
if [ $? -eq 0 ]; then echo "   ✅ 表结构创建成功"; else echo "   ❌ 失败"; exit 1; fi

# 3. 插入科目表
echo "📋 [2/4] 插入标准科目表..."
sqlite3 "${DB_PATH}" < "${SCRIPT_DIR}/cfo_chart_of_accounts.sql" 2>&1
if [ $? -eq 0 ]; then echo "   ✅ 科目表初始化成功"; else echo "   ⚠️ 部分科目已存在，跳过"; fi

# 4. 写入默认记忆
echo "🧠 [3/4] 初始化记忆系统..."
sqlite3 "${DB_PATH}" < "${SCRIPT_DIR}/cfo_memory_init.sql" 2>&1
if [ $? -eq 0 ]; then echo "   ✅ 记忆系统初始化成功"; else echo "   ⚠️ 部分记忆已存在，跳过"; fi

# 5. 校验
echo "🔍 [4/4] 校验..."
TABLE_COUNT=$(sqlite3 "${DB_PATH}" "SELECT COUNT(*) FROM sqlite_master WHERE type='table';")
ACCT_COUNT=$(sqlite3 "${DB_PATH}" "SELECT COUNT(*) FROM chart_of_accounts;")
MEM_COUNT=$(sqlite3 "${DB_PATH}" "SELECT COUNT(*) FROM agent_memory;")

echo "   数据表: ${TABLE_COUNT}/16"
echo "   科目数: ${ACCT_COUNT}"
echo "   记忆项: ${MEM_COUNT}"

if [ "${TABLE_COUNT}" -ge 16 ]; then
    echo "   ✅ 所有表就绪"
else
    echo "   ⚠️ 缺少表（${TABLE_COUNT}/16）"
fi

echo ""
echo "✅ AI CFO Agent 数据库初始化完成！"
echo ""
echo "下一步："
echo "  将 cfo_agent_skill.md 设为 Agent 的 System Prompt 或加载为 Skill"
echo ""
echo "  在 Agent 中加载后，即可开始使用："
echo '  "我们新注册了公司，请记录公司信息"'
echo '  "今天收到一笔客户款 10 万"'
echo '  "看看这个月利润"'
