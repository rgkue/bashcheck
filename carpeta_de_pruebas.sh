#!/bin/bash

mkdir -p pruebas

for i in {1..20}; do
    touch ./pruebas/archivo$i.txt
done
