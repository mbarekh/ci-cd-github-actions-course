#!/usr/bin/env bash

NODE_VERSION=24
ARTIFACT_NAME=spa-build
ARTIFACT_PATH=dist/

echo "node-version=$NODE_VERSION" >> "$GITHUB_OUTPUT"
echo "artifact-name=$ARTIFACT_NAME" >> "$GITHUB_OUTPUT"
echo "artifact-path=$ARTIFACT_PATH" >> "$GITHUB_OUTPUT"
