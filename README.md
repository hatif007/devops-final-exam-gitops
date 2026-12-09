
# Flask CI/CD & GitOps – DevOps Capstone Project

![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?logo=flask&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/GitHub_Actions-2088FF?logo=githubactions&logoColor=white)
![Kubernetes](https://img.shields.io/badge/Kubernetes-326CE5?logo=kubernetes&logoColor=white)
![Helm](https://img.shields.io/badge/Helm-0F1689?logo=helm&logoColor=white)
![Argo CD](https://img.shields.io/badge/Argo_CD-EF7B4D?logo=argo&logoColor=white)
![GitOps](https://img.shields.io/badge/GitOps-F05032?logo=git&logoColor=white)
![Trivy](https://img.shields.io/badge/Trivy-1904DA?logo=trivy&logoColor=white)

## Project Overview

This project is an end-to-end DevOps capstone developed as part of my professional DevOps training at John Bryce.

It demonstrates an automated software delivery lifecycle, combining Continuous Integration, containerization, security scanning, environment promotion, Kubernetes, Helm, and GitOps-based Continuous Deployment.

The application is a lightweight Python Flask service packaged as a Docker container. Versioned container images are published to Docker Hub and promoted through DEV, QA, and PRD environments using a dedicated GitOps repository.

The architecture separates application source code and CI/CD automation from declarative deployment configuration.

### Related Repositories

| Repository | Responsibility |
|---|---|
| [Application & CI/CD](https://github.com/hatif007/devops-final-exam-actions) | Application code, testing, container builds and environment promotion |
| [GitOps & Deployment](https://github.com/hatif007/devops-final-exam-gitops) | Kubernetes manifests, Helm charts, environment configuration and Argo CD |

---

## Key Engineering Features

- Automated CI/CD workflows using GitHub Actions.
- Automated Python application testing with Pytest.
- Code quality validation with Flake8.
- Static security analysis using Bandit.
- Docker image building and versioned publishing.
- Container vulnerability scanning with Trivy.
- Separation of application and infrastructure repositories.
- GitOps-based promotion across DEV, QA and PRD.
- Automated Helm and Kubernetes manifest validation.
- Reusable GitHub Actions workflows.
- Candidate image tag verification before PRD promotion.
- Declarative deployment architecture using Argo CD.
- Release traceability through Git commits and workflow artifacts.
- Git-based rollback strategy.

---

## Architecture

```mermaid
flowchart TD
    A["Developer / Git Commit"] --> B["GitHub Actions CI"]
    
    B --> C["Pytest"]
    B --> D["Flake8"]
    B --> E["Bandit"]
    
    C --> F["Docker Build"]
    D --> F
    E --> F
    
    F --> G["Trivy Security Scan"]
    G --> H{"Push to dev?"}
    
    H -->|No| I["Complete PR Validation"]
    H -->|Yes| J["Docker Hub"]
    
    J --> K["Update DEV Image Tag in GitOps"]
    K --> L["DEV Candidate"]
    L --> M["Update QA Image Tag"]
    
    M --> N["QA Manifest Validation"]
    
    N --> O["Helm Lint"]
    N --> P["Helm Template"]
    N --> Q["Kubeconform"]
    
    O --> R["QA JSON Report"]
    P --> R
    Q --> R
    
    R --> S{"QA Passed and Tag Matches?"}
    
    S -->|No| T["Stop Promotion"]
    S -->|Yes| U["Recheck Current QA Tag"]
    
    U --> V["Update PRD Image Tag"]
    
    K -.-> W["GitOps Repository"]
    M -.-> W
    V --> W
    
    W --> X["Argo CD"]
    X --> Y["Kubernetes"]
    
    Y --> Z1["DEV"]
    Y --> Z2["QA"]
    Y --> Z3["PRD"]
```

The promotion workflows update the desired deployment configuration in Git. Argo CD is responsible for the separate deployment and reconciliation process.

---

## Technology Stack

| Category | Technologies |
|---|---|
| Application | Python, Flask |
| Version Control | Git, GitHub |
| CI/CD | GitHub Actions |
| Automated Testing | Pytest |
| Code Quality | Flake8 |
| Static Security Analysis | Bandit |
| Containerization | Docker |
| Container Registry | Docker Hub |
| Vulnerability Scanning | Trivy |
| Container Orchestration | Kubernetes |
| Package Management | Helm |
| Manifest Validation | Kubeconform |
| Continuous Deployment | Argo CD |
| Deployment Methodology | GitOps |
| Configuration | YAML, JSON |
| Environments | DEV, QA, PRD |

---

## Repository Structure

```text
devops-final-exam-actions/
│
├── .github/
│   └── workflows/
│       ├── flask-ci.yaml
│       ├── cd-promotion.yaml
│       └── qa-tests.yaml
│
├── tests/
├── app.py
├── Dockerfile
├── requirements.txt
├── .gitignore
└── README.md
```

### Main Components

| Component | Description |
|---|---|
| `app.py` | Lightweight Flask web application |
| `tests/` | Automated application tests |
| `Dockerfile` | Docker image build configuration |
| `requirements.txt` | Python dependencies |
| `flask-ci.yaml` | Continuous Integration workflow |
| `cd-promotion.yaml` | Environment promotion workflow |
| `qa-tests.yaml` | Reusable QA validation workflow |

Workflow links in the following sections point to their respective branches.

---

## Continuous Integration (CI)

The CI workflow validates the application before building and publishing a container image.

Workflow:

[flask-ci.yaml](https://github.com/hatif007/devops-final-exam-actions/blob/dev/.github/workflows/flask-ci.yaml)

### CI Pipeline Stages

1. Run application tests using Pytest.
2. Validate Python code quality using Flake8.
3. Perform static security analysis using Bandit.
4. Build the Docker container image.
5. Scan the image using Trivy.
6. Publish a versioned image to Docker Hub on successful pushes to `dev`.
7. Update the DEV image tag in the GitOps repository.

```mermaid
flowchart LR
    A["PR or Push"] --> B["Tests"]
    B --> C["Lint"]
    C --> D["Security Analysis"]
    D --> E["Docker Build"]
    E --> F["Trivy Scan"]
    F --> G{"Push to dev?"}
    G -->|Yes| H["Publish Image"]
    H --> I["Update DEV"]
    G -->|No| J["Complete Validation"]
```

Pull requests run validation checks without publishing the container image.

---

## Container Image Versioning

Container images are published using versioned tags based on the GitHub Actions workflow run number.

Image naming convention:

```text
hatif007/devops-final-exam:github-<run-number>
```

Example:

```text
hatif007/devops-final-exam:github-67
```

This approach improves release traceability by linking image versions to CI workflow runs and GitOps configuration changes.

The release currently uses image tags rather than immutable image digests.

---

## Continuous Delivery and Environment Promotion

The promotion workflow uses the image tag recorded in DEV as the release candidate.

Workflow:

[cd-promotion.yaml](https://github.com/hatif007/devops-final-exam-actions/blob/main/.github/workflows/cd-promotion.yaml)

### Environment Strategy

| Environment | Purpose |
|---|---|
| DEV | Initial delivery of the application image |
| QA | Manifest validation and release candidate verification |
| PRD | Final desired deployment configuration |

```mermaid
flowchart LR
    A["DEV"] --> B["QA"]
    B --> C{"Validation Passed?"}
    C -->|Yes| D["PRD"]
    C -->|No| E["Stop Promotion"]
```

### Production Promotion Controls

The PRD update requires:

- Successful QA manifest validation.
- A tested image tag matching the release candidate.
- Verification of the current QA image tag before updating PRD.

The additional QA tag verification helps prevent promotion of a candidate that QA no longer references.

---

## Automated QA Validation

The reusable QA workflow validates the deployment configuration associated with the release candidate.

Workflow:

[qa-tests.yaml](https://github.com/hatif007/devops-final-exam-actions/blob/main/.github/workflows/qa-tests.yaml)

| Validation | Purpose |
|---|---|
| Helm Lint | Identify Helm chart configuration issues |
| Helm Template | Render Kubernetes manifests |
| Kubeconform | Validate Kubernetes resource schemas |
| Image Tag Verification | Identify the tested release candidate |
| JSON Artifact | Record validation outcomes and tested tag |

These checks validate deployment manifests and configuration.

They do not independently verify the availability or functionality of a live QA application endpoint.

---

## GitOps and Continuous Deployment

Deployment configuration is maintained in a dedicated GitOps repository:

[devops-final-exam-gitops](https://github.com/hatif007/devops-final-exam-gitops)

The separation between repositories allows application delivery and infrastructure configuration to evolve independently.

```mermaid
flowchart TD
    A["Application Repository"] --> B["GitHub Actions"]
    B --> C["Docker Hub"]
    B --> D["GitOps Repository"]
    D --> E["Helm Charts"]
    D --> F["Environment Values"]
    D --> G["Argo CD ApplicationSets"]
    E --> H["Argo CD"]
    F --> H
    G --> H
    H --> I["Kubernetes Cluster"]
```

Git stores the desired deployment state, while Argo CD handles Kubernetes reconciliation.

---

## Security and Code Quality

The project integrates security and quality tools into its CI workflow.

| Tool | Responsibility |
|---|---|
| Pytest | Automated application testing |
| Flake8 | Python linting and code quality |
| Bandit | Static analysis of Python security issues |
| Trivy | Container image vulnerability scanning |
| Kubeconform | Kubernetes manifest schema validation |

Trivy reports HIGH and CRITICAL vulnerability findings.

In the current implementation, vulnerability findings alone do not block image publishing.

A future improvement would be to implement an explicit vulnerability threshold and enforce security gates before publishing or promoting images.

---

## Release Traceability

The following release demonstrates how an application image is linked to its CI run and environment configuration changes.

### Release: github-67

| Stage | Evidence |
|---|---|
| CI Build | [CI Run #67](https://github.com/hatif007/devops-final-exam-actions/actions/runs/46232775308) |
| Container Image | `hatif007/devops-final-exam:github-67` |
| Promotion | [Promotion Run #26](https://github.com/hatif007/devops-final-exam-actions/actions/runs/46232908812) |
| DEV Update | [DEV Commit](https://github.com/hatif007/devops-final-exam-gitops/commit/2481eeb593014d4733d262359e64e1ce9cd373d3) |
| QA Update | [QA Commit](https://github.com/hatif007/devops-final-exam-gitops/commit/e6a4efb35d8e6c7b8b8d4d201a747d846ecce182) |
| PRD Update | [PRD Commit](https://github.com/hatif007/devops-final-exam-gitops/commit/d610f7bd9924d5a84fa4928326fedc69ebdfb5a5) |

CI Run #67 published the versioned container image and updated the DEV values file.

Promotion Run #26 validated the QA manifests and updated the PRD image tag.

These references provide traceability across CI, environment promotion, and GitOps configuration changes.

They do not independently establish that the application was successfully running in the Kubernetes production environment.

---

## Running the Application Locally

### Prerequisites

- Git
- Docker

### Clone the Repository

```bash
git clone https://github.com/hatif007/devops-final-exam-actions.git

cd devops-final-exam-actions
```

### Build the Docker Image

```bash
docker build -t flask-devops-app .
```

### Run the Container

```bash
docker run --rm -p 8082:8082 flask-devops-app
```

### Access the Application

```text
http://localhost:8082
```

### Application Endpoints

| Endpoint | Description |
|---|---|
| `/` | Application welcome message |
| `/online` | Application status endpoint |

### Validate the Application

```bash
curl http://localhost:8082/
```

Expected response:

```text
Hello! The Python application is running successfully.
```

Check application status:

```bash
curl http://localhost:8082/online
```

Expected HTTP status:

```text
200 OK
```

Expected JSON response:

```json
{
    "status": "online",
    "application": "alive"
}
```

---

## Running Tests Locally

With Python 3.13 installed, create a virtual environment:

```bash
python -m venv .venv
```

Activate the environment on Linux:

```bash
source .venv/bin/activate
```

Or on Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

Install the project dependencies:

```bash
python -m pip install -r requirements.txt
```

Run automated tests:

```bash
python -m pytest
```

Run code quality checks:

```bash
python -m flake8 app.py
```

Run static security analysis:

```bash
python -m bandit app.py
```

These commands provide local validation examples. Refer to the CI workflow for the exact automated configuration.

---

## GitOps Rollback Strategy

A Git-based rollback can restore a previous desired deployment configuration without rebuilding the application.

The proposed rollback process is:

1. Identify a previously validated container image tag.
2. Locate the relevant environment configuration change.
3. Revert the specific GitOps commit or restore the previous image tag.
4. Review and merge the configuration change.
5. Allow Argo CD to reconcile the desired state.
6. Verify the deployment status and application endpoint.

```mermaid
flowchart LR
    A["Deployment Issue"] --> B["Identify Previous Image Tag"]
    B --> C["Git Revert or Configuration Update"]
    C --> D["GitOps Repository"]
    D --> E["Argo CD Reconciliation"]
    E --> F["Kubernetes Deployment"]
    F --> G["Post-Rollback Validation"]
```

This describes the intended rollback strategy rather than evidence of a completed rollback in this specific release.

---

## What the Checks Establish

A successful promotion confirms that:

- The configured manifest checks passed.
- The tested image tag matched the release candidate.
- The desired deployment configuration was updated.
- Release-related Git changes can be traced.

However, it does not independently confirm:

- Live application endpoint availability.
- Successful Kubernetes rollout.
- Application health after Argo CD synchronization.
- End-to-end application functionality in QA or PRD.
- Immutable image identity through digest verification.

This distinction is important when evaluating CI/CD reliability and production readiness.

---

## Future Improvements

Potential enhancements include:

- Pinning container images by immutable SHA256 digest.
- Recording the exact GitOps commit in QA reports.
- Recording container image digests in release artifacts.
- Implementing live QA endpoint smoke tests.
- Adding post-sync application health validation.
- Enforcing vulnerability severity thresholds.
- Implementing software supply chain security controls.
- Adding SBOM generation and image signing.
- Expanding monitoring and observability.
- Automating rollback verification.

---

## Skills Demonstrated

This project demonstrates practical experience gained through hands-on DevOps training in:

- CI/CD pipeline design and implementation.
- Git-based software delivery.
- Containerization and image management.
- Automated testing and quality validation.
- Security scanning and DevSecOps fundamentals.
- Kubernetes deployment configuration.
- Helm chart management.
- GitOps principles and declarative deployments.
- Environment promotion and release management.
- Troubleshooting and technical documentation.
- Release traceability and engineering validation.

---

## Author

**Yoav Barel**

Junior DevOps Engineer Candidate

Professional DevOps Training — John Bryce

Background in Oracle ERP Cloud Implementation and Software Quality Assurance.

Focused on Cloud Infrastructure, Kubernetes, CI/CD, Automation and GitOps.

[GitHub Profile](https://github.com/hatif007)

---

*Developed as a practical DevOps capstone project to demonstrate modern software delivery, automation, infrastructure management, and continuous improvement practices.*
