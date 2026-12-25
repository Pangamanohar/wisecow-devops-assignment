# Wisecow — DevOps Practical Assignment

This repository contains a Dockerized version of the Wisecow Bash application,
Kubernetes manifests, a GitHub Actions build/push workflow with optional
Kubernetes deployment, TLS Ingress configuration, and two Bash utilities.

## Architecture

GitHub push → GitHub Actions → Docker Hub image → Kubernetes Deployment →
ClusterIP Service → NGINX Ingress (HTTPS/TLS) → Wisecow on port 4499.

## Repository contents

- `wisecow.sh`: Bash HTTP application.
- `Dockerfile`: container image definition.
- `k8s/`: Namespace, Deployment, Service and TLS Ingress manifests.
- `.github/workflows/ci-cd.yml`: image build/push; optional cluster deployment.
- `scripts/system-health.sh`: CPU, memory, disk and process monitoring.
- `scripts/application-health.sh`: HTTP application availability check.

## Run locally (requires Linux, Docker and Git)

```bash
git clone https://github.com/nyrahul/wisecow.git
# Copy wisecow.sh from this project into the cloned project root,
# then add this project's Dockerfile and supporting files.
docker build -t wisecow:local .
docker run --rm -p 4499:4499 wisecow:local
curl -i http://127.0.0.1:4499/
```

## Push image to Docker Hub

```bash
docker login
docker build -t YOUR_DOCKERHUB_USERNAME/wisecow:latest .
docker push YOUR_DOCKERHUB_USERNAME/wisecow:latest
```

Replace `DOCKERHUB_USERNAME` in `k8s/deployment.yaml` with your Docker Hub username.

## Deploy to Kubernetes

A Kubernetes cluster, kubectl context and an NGINX Ingress controller are
required. These commands have not been run as part of this starter package.

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get pods,svc -n wisecow
kubectl port-forward -n wisecow svc/wisecow 8080:80
```

Then browse to `http://127.0.0.1:8080/`.

## Enable HTTPS/TLS

1. Point a DNS hostname you control (for example `wisecow.example.com`) to the
   external IP/address of your Ingress controller.
2. Obtain a valid certificate/key for that hostname (for example with
   cert-manager and Let's Encrypt).
3. Create the TLS secret:

```bash
kubectl create secret tls wisecow-tls -n wisecow \
  --cert=fullchain.pem --key=privkey.pem
```

4. Replace `wisecow.example.com` in `k8s/ingress.yaml` with your real hostname.
5. Apply it: `kubectl apply -f k8s/ingress.yaml`.

Do not commit private keys, kubeconfig files, tokens or certificates' private
key material to GitHub.

## Configure GitHub Actions

Create a Docker Hub access token and add these repository secrets:

- `DOCKERHUB_USERNAME`
- `DOCKERHUB_TOKEN`

On every push to `main`, the workflow validates Bash syntax, builds the image
and pushes both `latest` and the commit-SHA tag.

### Optional Kubernetes continuous deployment

To enable the deployment job, configure:

- Secret `KUBE_CONFIG_B64`: base64-encoded kubeconfig for a dedicated,
  least-privilege deployment identity.
- Repository variable `ENABLE_K8S_DEPLOY`: `true`.

The runner must be able to reach the cluster API. For production, prefer
short-lived OIDC cloud credentials and a managed deployment approach rather
than storing long-lived cluster credentials.

## Problem Statement 2 — selected scripts

### 1. System health monitoring

```bash
chmod +x scripts/system-health.sh
./scripts/system-health.sh
```

Thresholds can be changed with `CPU_THRESHOLD`, `MEM_THRESHOLD` and
`DISK_THRESHOLD` environment variables. Output is also appended to
`system-health.log`.

### 2. Application health checker

```bash
chmod +x scripts/application-health.sh
./scripts/application-health.sh http://127.0.0.1:4499/
```

Exit code `0` indicates a successful HTTP 2xx response; non-zero indicates
an unavailable application or non-2xx response.

## Before submitting

- Replace all placeholders with your own registry username and real DNS name.
- Run and test the Docker build and Kubernetes deployment in a real environment.
- Configure GitHub secrets; never place credentials in source files.
- Add genuine screenshots of successful Docker build, running pods, service,
  HTTPS endpoint and successful GitHub Actions run.
- Set repository visibility to **Public**, as required by the assignment
  screenshot, unless the recruiter gives different instructions.
- Do not claim deployment/TLS/CI-CD succeeded until you have verified it.

## Verification status

This is a prepared starter submission package. It has not been built, deployed,
or tested against a live Kubernetes cluster in this environment. The TLS
Ingress requires a real hostname, an Ingress controller and a valid certificate.
