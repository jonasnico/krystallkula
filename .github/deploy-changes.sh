#!/usr/bin/env bash
set -eu

changes=$(git diff --name-only "$1" "$2" -- . ':(exclude,top,glob)*.md' ':(exclude,top)docs/**')
if [[ -n "$changes" ]]; then
  echo "deploy=true"
else
  echo "deploy=false"
fi
