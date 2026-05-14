#!/usr/bin/env bash
# setup_data.sh - 从 GitHub Release 下载评测数据并解压
#
# 用法:
#   bash setup_data.sh                  # 下载全部数据
#   bash setup_data.sh scholargym       # 只下载 ScholarGym
#   bash setup_data.sh pasa             # 只下载 PaSa
#   bash setup_data.sh misc             # 只下载 misc (AutoResearchBench + pasa-code)
#
# 前置要求: curl 或 wget, tar
# 数据来源: GitHub Release assets (private repo 需要 gh auth 或 GITHUB_TOKEN)

set -euo pipefail

# ========== 配置 ==========
# 修改为你的 GitHub 仓库和 Release tag
REPO="YOUR_GITHUB_ORG/academic-search-eval"
RELEASE_TAG="v0.1-data"

DATA_DIR="$(cd "$(dirname "$0")" && pwd)/data"

# Release asset 文件名
SCHOLARGYM_ASSET="scholargym-data.tar.gz"
PASA_ASSET="pasa-data.tar.gz"
MISC_ASSET="misc-data.tar.gz"

# ========== 工具函数 ==========

download_asset() {
    local asset_name="$1"
    local dest_dir="$2"
    local url

    echo "[*] 下载 ${asset_name} ..."

    if command -v gh &>/dev/null; then
        gh release download "$RELEASE_TAG" \
            --repo "$REPO" \
            --pattern "$asset_name" \
            --dir /tmp \
            --clobber
    elif [ -n "${GITHUB_TOKEN:-}" ]; then
        url="https://api.github.com/repos/${REPO}/releases/tags/${RELEASE_TAG}"
        asset_url=$(curl -sH "Authorization: token ${GITHUB_TOKEN}" "$url" \
            | python3 -c "import sys,json; assets=json.load(sys.stdin)['assets']; print(next(a['url'] for a in assets if a['name']=='${asset_name}'))")
        curl -L -H "Authorization: token ${GITHUB_TOKEN}" \
             -H "Accept: application/octet-stream" \
             "$asset_url" -o "/tmp/${asset_name}"
    else
        echo "[!] 需要 gh CLI 或设置 GITHUB_TOKEN 环境变量（private repo）"
        exit 1
    fi

    echo "[*] 解压 ${asset_name} -> ${dest_dir}/ ..."
    mkdir -p "$dest_dir"
    tar -xzf "/tmp/${asset_name}" -C "$dest_dir"
    rm -f "/tmp/${asset_name}"
    echo "[✓] ${asset_name} 完成"
}

# ========== 主逻辑 ==========

TARGET="${1:-all}"
mkdir -p "$DATA_DIR"

case "$TARGET" in
    scholargym)
        download_asset "$SCHOLARGYM_ASSET" "$DATA_DIR"
        ;;
    pasa)
        download_asset "$PASA_ASSET" "$DATA_DIR"
        ;;
    misc)
        download_asset "$MISC_ASSET" "$DATA_DIR"
        ;;
    all)
        download_asset "$SCHOLARGYM_ASSET" "$DATA_DIR"
        download_asset "$PASA_ASSET" "$DATA_DIR"
        download_asset "$MISC_ASSET" "$DATA_DIR"
        ;;
    *)
        echo "用法: bash setup_data.sh [scholargym|pasa|misc|all]"
        exit 1
        ;;
esac

echo ""
echo "========================================="
echo "数据下载完成！目录结构："
echo "========================================="
find "$DATA_DIR" -maxdepth 2 -type d | sort
echo ""
echo "下一步："
echo "  1. 构建 BM25 索引:  python3 eval/scholargym/build_bm25_index.py"
echo "  2. 复制 .env:       cp eval/scholargym/.env.example eval/scholargym/.env"
echo "  3. 填写 API key 后开始评测"
