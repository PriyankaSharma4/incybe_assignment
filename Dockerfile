# Docker-only workflow: no local Ruby/Rails needed. If backend/ has no Gemfile yet, the image
# generates the Rails skeleton around the committed app code (same as setup.sh).

# ---- 1. build the React UI
FROM node:20-slim AS web
WORKDIR /web
COPY frontend/package*.json ./
RUN npm install
COPY frontend/ ./
RUN npm run build

# ---- 2. Rails app (skeleton + gems)
FROM ruby:3.3-slim AS base
RUN apt-get update -qq && apt-get install -y --no-install-recommends \
      build-essential libpq-dev libyaml-dev git curl && rm -rf /var/lib/apt/lists/*
WORKDIR /rails
COPY backend/ /overlay/
RUN set -eux; \
    if [ ! -f /overlay/Gemfile ]; then \
      gem install rails --no-document; \
      EXTRA=""; \
      if [ "$(rails -v | awk '{print $2}' | cut -d. -f1)" -ge 8 ]; then \
        EXTRA="--skip-solid --skip-kamal --skip-thruster"; \
      fi; \
      rails new /tmp/skel --api --database=postgresql --skip-test --skip-git --skip-docker \
        --skip-action-mailer --skip-action-mailbox --skip-action-text --skip-active-storage \
        --skip-action-cable --skip-jbuilder --skip-bundle $EXTRA; \
      cp -Rn /tmp/skel/. /overlay/ || true; \
      rm -rf /tmp/skel; \
    fi; \
    cp -R /overlay/. /rails/; \
    rm -rf /overlay
RUN set -eux; \
    grep -q rspec-rails Gemfile || bundle add rspec-rails factory_bot_rails --group "development,test" --skip-install; \
    bundle install; \
    perl -pi -e 's/^\s*config\.force_ssl = true/  config.force_ssl = ENV["FORCE_SSL"] == "true"/; s/^\s*# config\.assume_ssl = true/  config.assume_ssl = ENV["FORCE_SSL"] == "true"/' config/environments/production.rb

# ---- 3a. test target:  docker compose --profile test run --rm api-test
FROM base AS test
ENV RAILS_ENV=test
CMD ["bash", "-c", "bin/rails db:create db:migrate && bundle exec rspec"]

# ---- 3b. production target (default): API + built UI in one image
FROM base AS prod
ENV RAILS_ENV=production RAILS_SERVE_STATIC_FILES=true RAILS_LOG_TO_STDOUT=true \
    BUNDLE_WITHOUT="development:test"
COPY --from=web /web/dist ./public
EXPOSE 3000
# db:prepare creates/migrates; db:seed is a no-op when data already exists.
CMD ["bash", "-c", "bin/rails db:prepare && bin/rails db:seed && bin/rails server -b 0.0.0.0 -p ${PORT:-3000}"]
