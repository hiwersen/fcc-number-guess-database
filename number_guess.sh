#! /bin/bash

START() {
  SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))
  echo $SECRET_NUMBER
}

START