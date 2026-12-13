#!/bin/bash
set -u
for spec in "Exam-Study-Site imgbot" "ModernReader imgbot" "ModernReader dependabot/npm_and_yarn/npm_and_yarn-ad7e6cfbc4" "ModernReader dependabot/npm_and_yarn/web/frontend/multi-b028f0034d" "carbon-negative dependabot/npm_and_yarn/npm_and_yarn-5e973b4e1a" "modern-tech-site imgbot" "mzc-breakfast imgbot" "sensory-shield imgbot" "StatSigCalculator dependabot/npm_and_yarn/npm_and_yarn-127e9d50d5"; do
  set -- $spec
  echo "刪除 $1 分支 $2"
  git push "https://github.com/TeWei02/$1.git" --delete "$2" || true
done
echo "機器人分支清理完成"
