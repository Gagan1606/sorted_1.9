# ---------------------------------------------------------
# 1. Base image: Node.js + Python 3.9 (needed for dlib wheel)
# ---------------------------------------------------------
FROM node:18-bullseye

# Install Python 3.9 + pip
RUN apt-get update && apt-get install -y python3 python3-pip python3-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 2. Install system deps needed by face_recognition
# ---------------------------------------------------------
RUN apt-get update && apt-get install -y \
    libopenblas-dev \
    liblapack-dev \
    libx11-dev \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------
# 3. Install Python libraries (FAST — uses prebuilt dlib wheel)
# ---------------------------------------------------------
    # Install required system libs
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-dev \
    libopenblas-dev \
    liblapack-dev \
    libx11-dev \
    && rm -rf /var/lib/apt/lists/*

RUN pip3 install --no-cache-dir dlib-bin==19.24.2

RUN pip3 install --no-cache-dir imagededup PyWavelets

# Install CPU-only PyTorch (no CUDA)
RUN pip3 install --no-cache-dir \
    torch==2.2.2 \
    torchvision==0.17.2 \
    --index-url https://download.pytorch.org/whl/cpu

# RUN pip3 install --no-cache-dir imagededup 

# Install face_recognition + deps WITHOUT pulling dlib again
RUN pip3 install --no-cache-dir --no-deps \
    face_recognition \
    pillow \
    numpy

# Install imagededup WITHOUT pulling GPU PyTorch



# Install Python packages using prebuilt wheels
# RUN pip3 install --no-cache-dir \
#     dlib-bin==19.24.2 \
#     face_recognition \
#     imagededup \
#     pillow \
#     numpy
# RUN pip install --no-cache-dir \
#     https://github.com/lavv17/dlib-prebuilt/releases/download/v19.24/dlib-19.24.2-cp39-cp39-manylinux2014_x86_64.whl \
#     face_recognition \
#     imagededup \
#     pillow \
#     numpy

# ---------------------------------------------------------
# 4. Copy your backend and frontend files
# ---------------------------------------------------------
WORKDIR /app
COPY . .

# ---------------------------------------------------------
# 5. Install Node dependencies
# ---------------------------------------------------------
RUN npm install

# ---------------------------------------------------------
# 6. Cloud Run requires your app to listen on PORT env var
# ---------------------------------------------------------
ENV PORT=3000

# ---------------------------------------------------------
# 7. Start backend
# ---------------------------------------------------------
CMD ["node", "backend.js"]






# FROM python:3.9-slim

# # Install system dependencies for dlib / face_recognition
# RUN apt-get update && apt-get install -y \
#     build-essential \
#     cmake \
#     python3-dev \
#     libopenblas-dev \
#     liblapack-dev \
#     libx11-dev \
#     && rm -rf /var/lib/apt/lists/*

# # Install Python dependencies
# RUN pip install face_recognition imagededup pillow numpy

# # Now install Node
# RUN apt-get update && apt-get install -y curl && \
#     curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
#     apt-get install -y nodejs

# WORKDIR /app

# COPY package*.json ./
# RUN npm install

# COPY . .

# ENV PORT=8080
# CMD ["node", "backend.js"]



# FROM node:22-alpine
# WORKDIR /app
# COPY package*.json ./
# RUN npm install --production
# COPY . .
# EXPOSE 3000
# CMD ["node", "backend.js"]



# FROM node:18

# # Install Python + pip and your Python deps
# RUN apt-get update && apt-get install -y python3 python3-pip && \
#     pip3 install face_recognition imagededup pillow numpy

# WORKDIR /usr/src/app

# COPY package*.json ./
# RUN npm install

# COPY . .   # copies backend.js, face_embed.py, image-dedup.py, docs/, etc.

# ENV PORT=8080
# CMD ["node", "backend.js"]
