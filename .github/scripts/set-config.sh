#!/usr/bin/env bash

NODE_VERSION=24
ARTIFACT_NAME=spa-build
ARTIFACT_PATH=dist/

AWS_S3_BUCKET_NAME=ci-cd-github-actions-course
AWS_REGION=us-east-1
AWS_ROLE_ARN=arn:aws:iam::685601738876:role/github-actions-s3-deploy-ci-cd-course

echo "node-version=$NODE_VERSION" >> "$GITHUB_OUTPUT"
echo "artifact-name=$ARTIFACT_NAME" >> "$GITHUB_OUTPUT"
echo "artifact-path=$ARTIFACT_PATH" >> "$GITHUB_OUTPUT"

echo "aws-s3-bucket-name=$AWS_S3_BUCKET_NAME" >> "$GITHUB_OUTPUT"
echo "aws-region=$AWS_REGION" >> "$GITHUB_OUTPUT"
echo "aws-role-arn=$AWS_ROLE_ARN" >> "$GITHUB_OUTPUT"