# Official Z Runner Build Image
# Includes: Zig 0.13.0, Android NDK r26b, CMake, Ninja, and Linux dependencies.

FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV ZIG_VERSION=0.13.0
ENV ANDROID_NDK_VERSION=r26b
ENV ANDROID_HOME=/opt/android-sdk
ENV NDK_HOME=${ANDROID_HOME}/ndk/${ANDROID_NDK_VERSION}

# Install core dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    unzip \
    xz-utils \
    cmake \
    ninja-build \
    python3 \
    python3-pip \
    # Raylib Linux dependencies (for host build/tests)
    libasound2-dev \
    libx11-dev \
    libxrandr-dev \
    libxi-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    libxcursor-dev \
    libxinerama-dev \
    libwayland-dev \
    libxkbcommon-dev \
    && rm -rf /var/lib/apt/lists/*

# Install Zig
RUN curl -L "https://ziglang.org/download/${ZIG_VERSION}/zig-linux-x86_64-${ZIG_VERSION}.tar.xz" -o zig.tar.xz && \
    tar -xf zig.tar.xz && \
    mv zig-linux-x86_64-${ZIG_VERSION} /opt/zig && \
    ln -s /opt/zig/zig /usr/local/bin/zig && \
    rm zig.tar.xz

# Install Android NDK (Minimal setup without full Studio)
RUN mkdir -p ${NDK_HOME} && \
    curl -L "https://dl.google.com/android/repository/android-ndk-${ANDROID_NDK_VERSION}-linux.zip" -o ndk.zip && \
    unzip ndk.zip -d /opt/android-sdk/ndk/tmp && \
    mv /opt/android-sdk/ndk/tmp/android-ndk-${ANDROID_NDK_VERSION}/* ${NDK_HOME} && \
    rm -rf ndk.zip /opt/android-sdk/ndk/tmp

# Set Environment Paths
ENV PATH="${PATH}:${NDK_HOME}"

WORKDIR /app

# Smoke test
RUN zig version && echo "NDK at $NDK_HOME"

CMD ["/bin/bash"]
