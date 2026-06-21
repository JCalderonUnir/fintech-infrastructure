#!/bin/bash

set -e

CLUSTER_NAME="fintech-cluster"
REGION="us-east-1"

echo "========================================="
echo "CREANDO CLUSTER EKS"
echo "========================================="

eksctl create cluster \
  --name "${CLUSTER_NAME}" \
  --region "${REGION}" \
  --version 1.33 \
  --nodes 2 \
  --node-type t3.small \
  --managed

echo "========================================="
echo "ACTUALIZANDO KUBECONFIG"
echo "========================================="

aws eks update-kubeconfig \
  --region "${REGION}" \
  --name "${CLUSTER_NAME}"

echo "========================================="
echo "VALIDANDO NODOS"
echo "========================================="

kubectl get nodes

echo "========================================="
echo "DESPLEGANDO RECURSOS"
echo "========================================="

kubectl apply -f namespace.yaml
kubectl apply -f configmap.yaml
kubectl apply -f secret.yaml

kubectl apply -f postgres/postgres-service.yaml
kubectl apply -f postgres/postgres-statefulset.yaml

kubectl apply -f backend/
kubectl apply -f gateway/
kubectl apply -f frontend/
kubectl apply -f security/

echo "========================================="
echo "ESPERANDO POSTGRES"
echo "========================================="

kubectl wait --for=condition=ready pod/postgres-0 -n fintech --timeout=180s

echo "========================================="
echo "REINICIANDO BACKEND"
echo "========================================="

kubectl rollout restart deployment/backend -n fintech

echo "========================================="
echo "ESPERANDO DESPLIEGUES"
echo "========================================="

kubectl rollout status deployment/backend -n fintech
kubectl rollout status deployment/gateway -n fintech
kubectl rollout status deployment/frontend -n fintech

echo "========================================="
echo "RECURSOS DESPLEGADOS"
echo "========================================="

kubectl get nodes
kubectl get all -n fintech
kubectl get svc -n fintech
kubectl get networkpolicy -n fintech

echo "========================================="
echo "URL PUBLICA"
echo "========================================="

URL=$(kubectl get svc frontend-service -n fintech -o jsonpath='{.status.loadBalancer.ingress[0].hostname}')

echo "http://${URL}"

echo "========================================="
echo "DESPLIEGUE FINALIZADO"
echo "========================================="