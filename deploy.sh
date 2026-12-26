#!/bin/bash
set -e
cd "$(dirname "$0")" # $0 récupère le argv 0 de la commande (le path du script) et dirname recup le dir
git pull
make up
