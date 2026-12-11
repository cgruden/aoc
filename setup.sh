#!/bin/bash
mkdir -p ~/aoc && cd ~/aoc
git init
python3 -m venv .venv
source .venv/bin/activate
pip install --upgrade pip
pip install advent-of-code-data
mkdir -p inputs
printf '.venv/\ninputs/\n' > .gitignore
