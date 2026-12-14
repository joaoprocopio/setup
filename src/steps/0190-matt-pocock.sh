#!/usr/bin/env bash
source "$(dirname "$0")/../lib.sh"

needs claude-code claude

# https://github.com/mattpocock/skills
claude plugin install mattpocock-skills@claude-plugins-official
