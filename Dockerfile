# Node only builds the assets.
FROM node:26-slim AS node

FROM ruby:4.0-trixie

COPY --from=node /usr/local/bin/node /usr/local/bin/node
COPY --from=node /usr/local/lib/node_modules /usr/local/lib/node_modules
RUN ln -s ../lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm && \
    npm install --global yarn@1.22.22

RUN mkdir /app
WORKDIR /app

COPY Gemfile Gemfile.lock ./
RUN gem install bundler && bundle install --jobs 10 --retry 5

ENV RAILS_ENV production
ENV RACK_ENV production
ENV RAILS_SERVE_STATIC_FILES true
COPY . ./

RUN bundle exec rake assets:precompile

CMD export SECRET_KEY_BASE=$(bundle exec rails secret) && \
    bundle exec rake db:migrate && \
    exec bundle exec rails s -b '0.0.0.0'
