#!/usr/bin/env bash
# Usage: load-image.sh <minikube profile> <image>
set -euo pipefail

profile="${1:?missing minikube profile}"
image="${2:?missing image name}"

minikube -p "$profile" image load "$image"
# Fail if the image did not arrive in the cluster
minikube -p "$profile" image ls | grep -F "$image"