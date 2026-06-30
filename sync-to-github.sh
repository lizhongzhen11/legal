#!/bin/bash
#
# sync-to-github.sh
# 将本地 legal skill 同步到 GitHub 开源目录，自动脱敏个人路径
#
# 用法：bash sync-to-github.sh
#

set -e

# 路径配置
SRC_DIR="C:/Users/29563/.agents/skills/legal"
DST_DIR="C:/Users/29563/project/legal"

echo "=== 开始同步 legal skill 到 GitHub 开源目录 ==="
echo ""

# 1. 清空目标目录（保留 .git 和 sync-to-github.sh）
echo "[1/5] 清空目标目录..."
cd "$DST_DIR"
find . -not -path './.git/*' -not -name '.git' -not -name 'sync-to-github.sh' -not -name 'README.md' -type f -delete 2>/dev/null || true
find . -not -path './.git/*' -not -name '.git' -type d -empty -delete 2>/dev/null || true
echo "  完成"

# 2. 复制全部文件
echo "[2/5] 复制源文件..."
cp -r "$SRC_DIR"/* "$DST_DIR/" 2>/dev/null || true
echo "  完成"

# 3. 脱敏处理——遍历所有 .md 文件逐个替换
echo "[3/5] 脱敏处理（个人路径）..."
for f in $(find "$DST_DIR" -type f -name "*.md"); do
  sed -i \
    -e 's|C:\\Users\\29563\\Desktop\\|~/Desktop/|g' \
    -e 's|C:\\\\Users\\\\29563\\\\Desktop\\\\|~/Desktop/|g' \
    -e 's|C:\\Users\\29563\\Documents\\Knowledge\\|~/Documents/Knowledge/|g' \
    -e 's|C:\\\\Users\\\\29563\\\\Documents\\\\Knowledge\\\\|~/Documents/Knowledge/|g' \
    -e 's|C:\\Users\\29563\\|~/|g' \
    -e 's|C:\\\\Users\\\\29563\\\\|~/|g' \
    "$f"
done
echo "  完成"

# 4. 脱敏处理——替换个人知识库名
echo "[4/5] 脱敏处理（知识库名）..."
for f in $(find "$DST_DIR" -type f -name "*.md"); do
  sed -i 's|jiangsu-labor-practice|your-kb-id|g' "$f"
done
echo "  完成"

# 5. 验证脱敏结果
echo "[5/5] 验证脱敏结果..."
echo ""

RESIDUAL=$(grep -rn "29563" "$DST_DIR" --include="*.md" 2>/dev/null || true)
if [ -z "$RESIDUAL" ]; then
  echo "  ✅ 未发现残留个人路径"
else
  echo "  ⚠️ 发现残留个人路径，请手动检查："
  echo "$RESIDUAL"
fi

RESIDUAL_KB=$(grep -rn "jiangsu-labor-practice" "$DST_DIR" --include="*.md" 2>/dev/null || true)
if [ -z "$RESIDUAL_KB" ]; then
  echo "  ✅ 未发现残留知识库名"
else
  echo "  ⚠️ 发现残留知识库名，请手动检查："
  echo "$RESIDUAL_KB"
fi

echo ""
echo "=== 同步完成 ==="
echo ""
echo "目标目录文件列表："
find "$DST_DIR" -type f -name "*.md" | sort
echo ""
echo "下一步："
echo "  cd $DST_DIR"
echo "  git add ."
echo "  git commit -m 'update'"
echo "  git push"
