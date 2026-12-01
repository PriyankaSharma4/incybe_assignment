#!/usr/bin/env bash
# One-time bootstrap: generates the standard Rails skeleton around the app code in ./backend,
# installs gems, creates databases, runs migrations + seed, and installs frontend packages.
# Requires: Ruby 3.2+, Rails 7.1+ (gem install rails), PostgreSQL running locally, Node 20+.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [ ! -f backend/Gemfile ]; then
  EXTRA=""
  if [ "$(rails -v | awk '{print $2}' | cut -d. -f1)" -ge 8 ]; then
    EXTRA="--skip-solid --skip-kamal --skip-thruster"
  fi
  rails new .rails_tmp --api --database=postgresql --skip-test --skip-git --skip-docker \
    --skip-action-mailer --skip-action-mailbox --skip-action-text --skip-active-storage \
    --skip-action-cable --skip-jbuilder $EXTRA
  cp -Rn .rails_tmp/. backend/ || true   # -n keeps the files already committed in ./backend
  rm -rf .rails_tmp
fi

cd backend
bundle add rspec-rails factory_bot_rails --group "development,test" --skip-install
bundle install
# Behind Render/Fly's TLS-terminating proxy
perl -pi -e 's/^\s*# config\.assume_ssl = true/  config.assume_ssl = true/' config/environments/production.rb
bin/rails db:create db:migrate
RAILS_ENV=test bin/rails db:create db:migrate
bin/rails db:seed
cd ../frontend
npm install

echo
echo "Done. Run:  (cd backend && bin/rails s)   and   (cd frontend && npm run dev)"
echo "Tests:      (cd backend && bundle exec rspec)   and   (cd frontend && npm test)"
