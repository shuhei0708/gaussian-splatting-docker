# Gaussian Splatting Docker Environment
FROM nvidia/cuda:11.8.0-devel-ubuntu22.04

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    wget \
    curl \
    build-essential \
    cmake \
    ninja-build \
    libglew-dev \
    libassimp-dev \
    libboost-all-dev \
    libgtk-3-dev \
    libopencv-dev \
    libglfw3-dev \
    libavdevice-dev \
    libavcodec-dev \
    libeigen3-dev \
    libxxf86vm-dev \
    libembree-dev \
    python3 \
    python3-pip \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

# Set Python3 as default
RUN update-alternatives --install /usr/bin/python python /usr/bin/python3 1

# Upgrade pip
RUN pip3 install --upgrade pip

# Install PyTorch with CUDA 11.8
RUN pip3 install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu118

# Install gsplat and dependencies
RUN pip3 install gsplat "numpy<2.0.0" plyfile opencv-python tqdm tyro imageio tensorboard \
    torchmetrics scikit-learn scipy viser pyyaml matplotlib splines lpips

# Install pycolmap for data parsing
RUN pip3 install git+https://github.com/rmbrualla/pycolmap@cc7ea4b7301720ac29287dbe450952511b32125e

# Install additional packages for training
RUN pip3 install git+https://github.com/nerfstudio-project/nerfview@4538024fe0d15fd1a0e4d760f3695fc44ca72787
RUN pip3 install --no-build-isolation git+https://github.com/rahul-goel/fused-ssim@328dc9836f513d00c4b5bc38fe30478b4435cbb5

# Clone gsplat repository for examples
WORKDIR /workspace
RUN git clone --depth 1 https://github.com/nerfstudio-project/gsplat.git

# Set working directory
WORKDIR /workspace/data

# Default command
CMD ["/bin/bash"]
