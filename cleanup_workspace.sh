#!/bin/bash

# 清理脚本：删除多个 workspace 和 agents 目录下的内容
# 保留文件和目录列表（用于 workspace 目录）
KEEP_ITEMS=("AGENTS.md" "HEARTBEAT.md" "IDENTITY.md" "SOUL.md" "TOOLS.md" "USER.md" ".openclaw" ".git" "BOOTSTRAP.md")

# workspace 目标目录列表
WORKSPACE_DIRS=(
    "$HOME/.openclaw/workspace-test1"
    "$HOME/.openclaw/workspace-test2"
    "$HOME/.openclaw/workspace-test3"
    "$HOME/.openclaw/workspace-test4"
    "$HOME/.openclaw/workspace-test5"
)

# agents 目标目录列表（删除这些目录下的所有内容）
AGENTS_DIRS=(
    "$HOME/.openclaw/agents/test1"
    "$HOME/.openclaw/agents/test2"
    "$HOME/.openclaw/agents/test3"
    "$HOME/.openclaw/agents/test4"
    "$HOME/.openclaw/agents/test5"
)

# 存储所有要删除的内容
declare -a ALL_DELETE_ITEMS

echo "=========================================="
echo "工作空间清理脚本"
echo "=========================================="
echo ""
echo "保留文件和目录：${KEEP_ITEMS[*]}"
echo ""

# 第一步：收集所有要删除的内容
echo "正在扫描目录..."

# 处理 workspace 目录
for target_dir in "${WORKSPACE_DIRS[@]}"; do
    if [ ! -d "$target_dir" ]; then
        echo "⚠️  目录不存在，跳过：$target_dir"
        continue
    fi

    cd "$target_dir" || continue

    # 处理普通文件和目录
    for item in *; do
        [ "$item" = "*" ] && continue

        # 检查是否在保留列表中
        keep=false
        for keep_item in "${KEEP_ITEMS[@]}"; do
            if [ "$item" = "$keep_item" ]; then
                keep=true
                break
            fi
        done

        if [ "$keep" = false ]; then
            ALL_DELETE_ITEMS+=("$target_dir/$item")
        fi
    done

    # 处理隐藏文件和目录
    for item in .*; do
        # 跳过 . 和 ..
        [ "$item" = "." ] && continue
        [ "$item" = ".." ] && continue
        [ "$item" = "*" ] && continue
        # 检查是否是实际存在的文件（避免字面 .* 的情况）
        [ -e "$target_dir/$item" ] || continue

        # 检查是否在保留列表中
        keep=false
        for keep_item in "${KEEP_ITEMS[@]}"; do
            if [ "$item" = "$keep_item" ]; then
                keep=true
                break
            fi
        done

        if [ "$keep" = false ]; then
            ALL_DELETE_ITEMS+=("$target_dir/$item")
        fi
    done
done

# 处理 agents 目录（删除所有内容）
for target_dir in "${AGENTS_DIRS[@]}"; do
    if [ ! -d "$target_dir" ]; then
        echo "⚠️  目录不存在，跳过：$target_dir"
        continue
    fi

    cd "$target_dir" || continue

    # 处理普通文件和目录
    for item in *; do
        [ "$item" = "*" ] && continue
        ALL_DELETE_ITEMS+=("$target_dir/$item")
    done

    # 处理隐藏文件和目录
    for item in .*; do
        # 跳过 . 和 ..
        [ "$item" = "." ] && continue
        [ "$item" = ".." ] && continue
        [ "$item" = "*" ] && continue
        # 检查是否是实际存在的文件（避免字面 .* 的情况）
        [ -e "$target_dir/$item" ] || continue
        ALL_DELETE_ITEMS+=("$target_dir/$item")
    done
done

# 第二步：显示要删除的内容
echo ""
echo "=========================================="
echo "将要删除的文件和目录："
echo "=========================================="

if [ ${#ALL_DELETE_ITEMS[@]} -eq 0 ]; then
    echo "没有需要删除的内容"
    exit 0
fi

for item in "${ALL_DELETE_ITEMS[@]}"; do
    # 显示详细信息
    if [ -d "$item" ]; then
        echo "📁 [目录] $item"
    elif [ -f "$item" ]; then
        echo "📄 [文件] $item"
    else
        echo "❓ [其他] $item"
    fi
done

echo ""
echo "总计：${#ALL_DELETE_ITEMS[@]} 项"
echo ""

# 第三步：用户确认
read -p "确认删除以上所有内容？请输入 'yes' 确认: " confirm

if [ "$confirm" != "yes" ]; then
    echo "操作已取消"
    exit 0
fi

# 第四步：执行删除
echo ""
echo "=========================================="
echo "开始清理..."
echo "=========================================="

deleted_count=0
for item in "${ALL_DELETE_ITEMS[@]}"; do
    if [ -e "$item" ]; then
        rm -rf "$item"
        echo "✓ 已删除：$item"
        ((deleted_count++))
    else
        echo "⊘ 跳过（不存在）：$item"
    fi
done

echo ""
echo "=========================================="
echo "清理完成！"
echo "=========================================="
echo "共删除 $deleted_count 项"
echo ""
echo "各目录保留的文件："
echo "--- Workspace 目录 ---"
for target_dir in "${WORKSPACE_DIRS[@]}"; do
    if [ -d "$target_dir" ]; then
        echo ""
        echo "📂 $target_dir"
        ls -la "$target_dir" | grep -E '^-' | awk '{print "  " $9 " (" $5 " bytes)"}'
    fi
done
echo ""
echo "--- Agents 目录 ---"
for target_dir in "${AGENTS_DIRS[@]}"; do
    if [ -d "$target_dir" ]; then
        echo ""
        echo "📂 $target_dir"
        ls -la "$target_dir" | grep -E '^-' | awk '{print "  " $9 " (" $5 " bytes)"}'
    fi
done
