# Optimized for MDE4CPP runtime builds
ARG JAVA_VERSION=21
# noble (glibc 2.39, GCC 14 runtime): binaries built with the host's newer GCC need
# GLIBCXX >= 3.4.32 / glibc >= 2.34, which jammy (GCC 11) cannot provide.
ARG OS_VERSION=noble

FROM eclipse-temurin:${JAVA_VERSION}-jdk-${OS_VERSION}
ARG OS_VERSION

LABEL org.opencontainers.image.title="MDE4CPP" \
      org.opencontainers.image.description="Docker environment for MDE4CPP" \
      org.opencontainers.image.authors="MDE4CPP Team"

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ENV JAVA_HOME=/opt/java/openjdk \
    MDE4CPP_HOME=/home/mde4cpp/git/MDE4CPP \
    LANG=C.UTF-8 \
    LANGUAGE=C.UTF-8 \
    LC_ALL=C.UTF-8

# Configure apt caching, add Kitware repo, and install dependencies
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
    && echo 'Binary::apt::APT::Keep-Downloaded-Packages "true";' > /etc/apt/apt.conf.d/keep-cache \
    && export DEBIAN_FRONTEND=noninteractive \
    && apt-get update && apt-get install -y --no-install-recommends ca-certificates gnupg wget \
    && mkdir -p /etc/apt/keyrings \
    && wget -O - https://apt.kitware.com/keys/kitware-archive-latest.asc | gpg --dearmor -o /etc/apt/keyrings/kitware-archive-keyring.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/kitware-archive-keyring.gpg] https://apt.kitware.com/ubuntu/ ${OS_VERSION} main" > /etc/apt/sources.list.d/kitware.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
    bash \
    build-essential \
    ccache \
    cmake \
    g++ \
    g++-14 \
    gcc-14 \
    g++-mingw-w64-x86-64 \
    gcc \
    gcc-mingw-w64-x86-64 \
    git \
    mingw-w64 \
    ninja-build \
    sudo \
    tar \
    unzip \
    uuid-dev \
    && update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-14 100 --slave /usr/bin/g++ g++ /usr/bin/g++-14 \
    && update-alternatives --install /usr/bin/cc cc /usr/bin/gcc-14 100 \
    && update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++-14 100 \
    && update-alternatives --set x86_64-w64-mingw32-g++ /usr/bin/x86_64-w64-mingw32-g++-posix 2>/dev/null || true \
    && update-alternatives --set x86_64-w64-mingw32-gcc /usr/bin/x86_64-w64-mingw32-gcc-posix 2>/dev/null || true

ARG USER_UID=1000
ARG USER_GID=1000

# Configure non-root user with passwordless sudo
# The noble base image ships an 'ubuntu' user (uid/gid 1000); drop it so the ids are free.
RUN (userdel -r ubuntu 2>/dev/null || true) && (groupdel ubuntu 2>/dev/null || true) \
    && groupadd --gid ${USER_GID} mde4cpp || true \
    && useradd --uid ${USER_UID} --gid ${USER_GID} -m -s /bin/bash -d /home/mde4cpp mde4cpp \
    && echo "mde4cpp ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/mde4cpp \
    && chmod 0440 /etc/sudoers.d/mde4cpp \
    && mkdir -p /home/mde4cpp/.gradle \
    && chown mde4cpp:mde4cpp /home/mde4cpp/.gradle \
    && mkdir -p /home/mde4cpp/.cache/ccache /home/mde4cpp/git \
    && chown -R mde4cpp:mde4cpp /home/mde4cpp/.cache /home/mde4cpp/git

# ccache: writable by default, also without a volume. Repo is mounted at git/MDE4CPP, so
# git/ is also a writable place for sibling worktrees (inside the repo gradle picks them up).
ENV CCACHE_DIR=/home/mde4cpp/.cache/ccache \
    CCACHE_MAXSIZE=10G

WORKDIR /home/mde4cpp/git/MDE4CPP
USER mde4cpp
CMD ["/bin/bash"]
