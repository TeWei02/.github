#!/bin/bash
# 把指定倉庫的所有 commit 作者改成 TeWei02，移除 Manus / Copilot 共同作者標記，
# 然後 force push。執行前會先備份 bundle 到 ~/github-backup-日期/。
# 用法：bash rewrite-authors.sh          （正式執行，會 force push）
#       DRY_RUN=1 bash rewrite-authors.sh（只改本機，不推送，先檢查）
set -euo pipefail

REPOS=(
  TeWei02
  Real-time-Packet-Monitoring-and-Traffic-Statistics-System
  Robotic-Navigation-and-Exploration
  StatSigCalculator
  agent-commons
  calc-tracker
  carbon-negative
  iq-analysis-bot
  modern-tech-eu-2023-1230
  multithreaded-file-transfer-scheduler-simulator
  qbridge
  vocabulary-cards
  wildstream-guardian
  writings
  agent_full
  Davin-daily-briefs
  final-project-ros2-navigation
  application-package-system
  mpi-parallel-merge-sort
)
OWNER="TeWei02"
NAME="Te-Wei Ko"
EMAIL="229563995+TeWei02@users.noreply.github.com"
WORK="$(mktemp -d)"
BACKUP="$HOME/github-backup-$(date +%Y%m%d-%H%M)"
mkdir -p "$BACKUP"
echo "工作目錄：$WORK"
echo "備份目錄：$BACKUP"

for repo in "${REPOS[@]}"; do
  echo ""
  echo "===== $repo ====="
  git clone --mirror "https://github.com/$OWNER/$repo.git" "$WORK/$repo.git"
  cd "$WORK/$repo.git"
  git bundle create "$BACKUP/$repo.bundle" --all >/dev/null
  echo "已備份 $BACKUP/$repo.bundle"

  export FILTER_BRANCH_SQUELCH_WARNING=1
  # TeWei02 的 output 分支是蛇圖自動生成，只改 main，不要動 output
  if [ "$repo" = "TeWei02" ]; then REV_ARGS="main"; else REV_ARGS="--branches --tags"; fi
  git filter-branch -f \
    --env-filter "
      export GIT_AUTHOR_NAME='$NAME'
      export GIT_AUTHOR_EMAIL='$EMAIL'
      export GIT_COMMITTER_NAME='$NAME'
      export GIT_COMMITTER_EMAIL='$EMAIL'
    " \
    --msg-filter "sed -E '/^Co-authored-by:.*(Manus|Copilot|copilot|dev-agent@manus\.ai)/d'" \
    --tag-name-filter cat -- $REV_ARGS >/dev/null

  # 清掉 filter-branch 留下的改寫前參照，避免舊作者被推回去
  git for-each-ref --format='%(refname)' refs/original/ | while read -r ref; do
    git update-ref -d "$ref"
  done
  git reflog expire --expire=now --all >/dev/null 2>&1 || true

  echo "改寫後作者："
  git log --branches --tags --format='%an <%ae>' | sort | uniq -c
  echo "殘留 Manus/Copilot 共同作者標記：$(git log --branches --tags --format='%B' | grep -ciE 'co-authored-by:.*(manus|copilot)' || true) 行"

  # 刪掉機器人留下的舊分支（imgbot / dependabot / copilot），連同它們的 PR 一起關閉
  BOT_BRANCHES=$(git for-each-ref --format='%(refname:short)' refs/heads/ | grep -E '^(imgbot|dependabot/|copilot/)' || true)
  if [ -n "$BOT_BRANCHES" ]; then echo "機器人分支：$BOT_BRANCHES"; fi

  # mirror clone 預設禁止指定 refspec 推送，推之前先關掉 mirror 模式
  git config remote.origin.mirror false
  git config --unset-all remote.origin.fetch || true

  if [ "${DRY_RUN:-0}" = "1" ]; then
    echo "DRY_RUN：不推送"
  else
    for b in $BOT_BRANCHES; do git push origin --delete "$b" || true; done
    if [ "$repo" = "TeWei02" ]; then
      git push --force origin main
    else
      git push --force --all origin
      git push --force --tags origin || true
    fi
    echo "已 force push $repo"
  fi
done

echo ""
echo "全部完成。備份在 $BACKUP，確認 GitHub Contributors 只剩 TeWei02 後可自行刪除備份。"
echo "注意：本機舊 clone 不要再 push，重新 clone 一份新的。"
