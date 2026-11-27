#!/usr/bin/env bash
set -euo pipefail

# 一键安装 Spec + Swarm Skills 到 Antigravity/Gemini 配置目录（macOS / Linux）
# 用法：
#   bash ./install.sh                  # 安装到全局 ~/.gemini/config/skills/
#   bash ./install.sh /path/to/project # 安装到指定项目的 .agents/skills/

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_SKILLS_DIR="${SCRIPT_DIR}/skills"

if [[ ! -d "${SOURCE_SKILLS_DIR}" ]]; then
  echo "错误：未找到源目录 ${SOURCE_SKILLS_DIR}" >&2
  exit 1
fi

if [[ -z "${1:-}" ]]; then
  CONFIG_ROOT="${HOME}/.gemini/config"
  DEST_SKILLS_DIR="${CONFIG_ROOT}/skills"
  BACKUP_BASE_DIR="${CONFIG_ROOT}/skills-backup"
  SCOPE_LABEL="全局目录"
else
  TARGET_PROJECT="$1"
  DEST_SKILLS_DIR="${TARGET_PROJECT}/.agents/skills"
  BACKUP_BASE_DIR="${TARGET_PROJECT}/.agents/skills-backup"
  SCOPE_LABEL="项目目录"
fi

mkdir -p "${DEST_SKILLS_DIR}"

# 自动备份已存在的 spec* 目录（放在 skills/ 之外，避免被重复加载）
shopt -s nullglob
EXISTING_SPECS=("${DEST_SKILLS_DIR}"/spec*)
if [[ ${#EXISTING_SPECS[@]} -gt 0 ]]; then
  TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
  BACKUP_DIR="${BACKUP_BASE_DIR}/spec-${TIMESTAMP}"
  mkdir -p "${BACKUP_DIR}"
  for dir in "${EXISTING_SPECS[@]}"; do
    [[ -d "${dir}" ]] && cp -R "${dir}" "${BACKUP_DIR}/"
  done
  echo "[备份] 已将原有 spec skills 备份至: ${BACKUP_DIR}"
fi

# 安装最新 skills
COUNT=0
for dir in "${SOURCE_SKILLS_DIR}"/*; do
  if [[ -d "${dir}" ]]; then
    NAME="$(basename "${dir}")"
    TARGET_DIR="${DEST_SKILLS_DIR}/${NAME}"
    rm -rf "${TARGET_DIR}"
    cp -R "${dir}" "${TARGET_DIR}"
    echo "[安装] ${NAME} -> ${TARGET_DIR}"
    COUNT=$((COUNT + 1))
  fi
done

echo ""
echo "完成！已将 ${COUNT} 个 Skill 安装到${SCOPE_LABEL}：${DEST_SKILLS_DIR}"
echo "请新开一个 Antigravity/Gemini 对话以加载最新 Skill。"
