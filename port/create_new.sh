#!/bin/sh
mkdir $1
touch $1/url.txt
ln -s ../example/Makefile $1/Makefile