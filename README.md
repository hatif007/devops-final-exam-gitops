# Kubernetes GitOps & Continuous Deployment | DevOps Capstone

![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white) ![Helm](https://img.shields.io/badge/Helm-0F1689?logo=helm&logoColor=white) ![Argo CD](https://img.shields.io/badge/Argo_CD-EF7B4D?logo=argo&logoColor=white) ![GitOps](https://img.shields.io/badge/GitOps-F05032?logo=git&logoColor=white)

## Overview

This repository is the declarative deployment component of my John Bryce DevOps capstone. It manages a Flask application across DEV, QA and PRD using one reusable Helm chart, environment-specific values, and Argo CD ApplicationSet reconciliation.

Application code, container image builds, tests and environment promotion workflows are maintained in the companion [Application & CI/CD repository](https://github.com/hatif007/devops-final-exam-actions). This repository contains deployment configuration, not application source code.

```mermaid
flowchart TD
    A[Application CI and promotion workflows] -->|Commit image tags| B[GitOps main branch]
    A -->|Publish image| C[Docker Hub]
    B --> D[Argo CD ApplicationSet]
    B --> E[Shared Helm chart]
    B --> F[Environment values]
    E --> G[Argo CD applications]
    F --> G
    D --> G
    G --> H[DEV namespace]
    G --> I[QA namespace]
    G --> J[PRD namespace]
    C -.->|Kubernetes image pull| H
    C -.-> I
    C -.-> J
    J --> K[PostSync HTTP smoke test]
```

## Repository structure

```text
applicationsets/
  flask-applicationset.yaml
charts/devops-final-exam/
  Chart.yaml
  values.yaml
  .helmignore
  templates/
    _helpers.tpl
    deployment.yaml
    service.yaml
    ingress.yaml
    prd-smoke-test.yaml
environments/
  dev/values.yaml
  qa/values.yaml
  prd/values.yaml
README.md
```

## Environment configuration

The following values were observed in `main` on December 9, 2026. They represent desired state, not live cluster measurements.

| Setting | DEV | QA | PRD |
|---|---:|---:|---:|
| Image tag | github-67 | github-67 | github-67 |
| Replicas | 2 | 1 | 5 |
| Container port | 8082 | 8082 | 8082 |
| CPU request | 100m | 100m | 200m |
| CPU limit | 500m | 500m | 500m |
| Memory request | 512Mi | 512Mi | 512Mi |
| Memory limit | 2Gi | 2Gi | 2Gi |
| Ingress | Disabled | Disabled | Disabled |

Image repository: `hatif007/devops-final-exam`. PRD explicitly enables the smoke-test Job; QA disables it.

## ApplicationSet and GitOps reconciliation

The [ApplicationSet](applicationsets/flask-applicationset.yaml) uses a Git directory generator for `environments/dev`, `environments/qa` and `environments/prd`. It generates `dev-flask-app`, `qa-flask-app` and `prd-flask-app`, respectively, targeting the corresponding namespace on the destination cluster.

Each application uses `charts/devops-final-exam` and loads its environment-specific values from `../../{{path}}/values.yaml`. The declared sync policy enables automated sync, pruning, self-healing and namespace creation.

- **Automated sync:** reconcile changes to desired state in Git.
- **Self-heal:** reconcile supported live-state drift against Git.
- **Prune:** remove resources no longer declared in desired state.
- **CreateNamespace:** create the destination namespace when required.

## Delivery and validation

```mermaid
flowchart LR
    A[DEV image tag] --> B[QA image tag]
    B --> C[Helm lint and render]
    C --> D[Kubeconform and tag report]
    D --> E{Promotion checks pass?}
    E -->|No| F[Stop promotion]
    E -->|Yes| G[PRD desired tag]
    G --> H[Argo CD sync]
    H --> I[PRD PostSync smoke test]
```

The companion Actions repository updates DEV, validates QA manifests and conditionally updates PRD. Its default-branch workflow also rechecks the current QA image tag. Argo CD handles deployment separately from those Git updates.

## Validate manifests locally

Prerequisites: Git and Helm; Kubeconform is optional for additional schema validation.

```bash
git clone https://github.com/hatif007/devops-final-exam-gitops.git
cd devops-final-exam-gitops
helm lint charts/devops-final-exam -f environments/qa/values.yaml --strict
helm template qa-test charts/devops-final-exam -f environments/qa/values.yaml
helm template qa-test charts/devops-final-exam -f environments/qa/values.yaml | kubeconform -strict -summary
```

To render another environment, use its values file and an appropriate release name. These commands are validation examples, not evidence of a new execution.

## Deploy to a training cluster

Prerequisites: a configured Kubernetes context and an installed Argo CD instance in namespace `argocd`, with permissions and access to the repository and image registry. Review the context before applying anything. This command creates or updates the ApplicationSet and can trigger automated deployment to all three namespaces.

```bash
kubectl config current-context
kubectl apply -f applicationsets/flask-applicationset.yaml
kubectl get applications -n argocd
kubectl get deployments,pods,services -n dev
kubectl get deployments,pods,services -n qa
kubectl get deployments,pods,services -n prd
```

## PRD smoke test and live verification

The [PRD smoke-test template](charts/devops-final-exam/templates/prd-smoke-test.yaml) defines a Kubernetes Job with the `argocd.argoproj.io/hook: PostSync` annotation. When enabled, its curl container requests `http://prd-flask-app-service:80` using `-fsS`, so HTTP errors or connection failures can fail the command.

A separate [manual PRD E2E workflow](https://github.com/hatif007/devops-final-exam-actions/blob/main/.github/workflows/prd-e2e.yaml) checks Minikube status, deployment rollout and service HTTP response using a self-hosted runner. Neither check is evidence of a successful live run merely because its configuration exists.

## Git-based rollback (proposed procedure)

Identify a known-good image tag and the relevant environment-specific change. Revert that configuration commit or restore the previous tag through a reviewed change, then allow Argo CD to reconcile. Verify rollout, application health and the actual running image. A rollback was not independently exercised for this repository during this review.

```mermaid
flowchart LR
    A[Identify known-good tag] --> B[Review and revert Git change]
    B --> C[Argo CD reconciliation]
    C --> D[Verify rollout and HTTP health]
```

## Release evidence

The existing documentation links the `github-67` release to [DEV](https://github.com/hatif007/devops-final-exam-gitops/commit/2481eeb593014d4733d262359e64e1ce9cd373d3), [QA](https://github.com/hatif007/devops-final-exam-gitops/commit/e6a4efb35d8e6c7b8b8d4d201a747d846ecce182) and [PRD](https://github.com/hatif007/devops-final-exam-gitops/commit/d610f7bd9924d5a84fa4928326fedc69ebdfb5a5) configuration commits. The current values were inspected; the historical commits and live sync outcomes were not independently revalidated.

## Next improvements

- Add readiness and liveness probes to the capstone Deployment template.
- Pin application and smoke-test images by digest or controlled immutable version.
- Introduce explicit smoke-test hook cleanup and retry policies.
- Verify live QA health and record Argo CD sync and rollout evidence per release.
- Review resource sizing against actual usage.

## Author

**Yoav Barel** — Junior DevOps Engineer candidate | John Bryce DevOps training

[GitHub profile](https://github.com/hatif007) · [Application & CI/CD](https://github.com/hatif007/devops-final-exam-actions)
