#!/bin/bash

CLUSTER_NAME="fintech-cluster"
REGION="us-east-1"

eksctl delete cluster \
  --name ${CLUSTER_NAME} \
  --region ${REGION}