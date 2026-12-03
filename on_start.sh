#!/bin/bash
# SageMaker notebook-instance lifecycle script (runs every time the instance starts).
# Installs the dependencies of the OCR project: Tesseract, PyTesseract, OpenCV and YOLOv3 (Ultralytics).
# Not tested on a real instance: SageMaker platform images differ (Amazon Linux 2 / 2023), so if a
# step fails, run it by hand in a notebook terminal and adjust.
set -x

sudo -u ec2-user -i <<'EOF'
# Tesseract engine: EPEL package first, conda-forge as fallback
(sudo amazon-linux-extras install epel -y && sudo yum install -y tesseract) \
  || (sudo dnf install -y tesseract) \
  || (source /home/ec2-user/anaconda3/bin/activate && conda install -y -c conda-forge tesseract)

# Python packages, installed into the PyTorch conda environment that ships with the instance
ENV=$(ls /home/ec2-user/anaconda3/envs | grep -i pytorch | head -1)
source /home/ec2-user/anaconda3/bin/activate "$ENV"
pip install --quiet pytesseract opencv-python-headless ultralytics
source /home/ec2-user/anaconda3/bin/deactivate
EOF
