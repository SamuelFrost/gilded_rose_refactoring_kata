ARG RUBY_VERSION=3.4.9
FROM docker.io/library/ruby:$RUBY_VERSION-slim

WORKDIR /app

# use a non root user to prevent permission issues with shared files between the host and the container such as Gemfile.lock
# Build args: set by compose from .env (populated by devcontainer initializeCommand with host id -u)
# most mac users will have a uid of 501 most linux users will have a uid of 1000
ARG DEVELOPER_UID=501

# Create developer group (no fixed GID) and user matching host UID
RUN groupadd --system developer && \
    useradd --system --uid ${DEVELOPER_UID} --gid developer --create-home --shell /bin/bash developer

USER developer:developer

COPY --chown=developer:developer Gemfile Gemfile.lock ./

RUN gem install bundler -v $(awk '/^BUNDLED WITH$/{getline; print $1}' Gemfile.lock)
RUN bundle install

# keep the container running
CMD ["bundle", "exec", "ruby", "gilded_rose.rb"]