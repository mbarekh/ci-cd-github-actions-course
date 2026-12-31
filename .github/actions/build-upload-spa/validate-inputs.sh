#!/usr/bin/env bash

if [[ -z "$NODE_VERSION" ]]; then
  echo "Error: node-version input is required."
  exit 1
fi

if [[ -z "$ARTIFACT_NAME" ]]; then
  echo "Error: artifact-name input is required."
  exit 1
fi

if [[ -z "$ARTIFACT_PATH" ]]; then
  echo "Error: artifact-path input is required."
  exit 1
fi
