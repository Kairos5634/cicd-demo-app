# CI/CD Pipeline with Jenkins and AWS ECS

An end-to-end CI/CD pipeline for a small Node.js app: automated tests, a code quality gate, image scanning, staging deployment and an approved production release.

## Architecture

```mermaid
flowchart LR
    Dev[Developer] -->|push / PR| GH[GitHub]
    GH -->|webhook| J[Jenkins controller on EC2]
    J -->|starts| A[Build agent on ECS]
    A -->|analysis| S[SonarQube]
    S -->|quality gate| J
    A -->|push image| ECR[Amazon ECR]
    ECR --> ST[ECS Fargate: staging]
    ECR --> PR[ECS Fargate: production]
    J -->|notify| SL[Slack]
```

## Screenshots

### Staging pipeline (`develop`)
![Staging pipeline](docs/staging-pipeline.png)

### Manual approval (`main`)
![Production approval](docs/approval.png)

### Production pipeline (`main`)
![Production pipeline](docs/production-pipeline.png)

### SonarQube quality gate
![SonarQube overview](docs/sonarqube.png)

### Slack notifications
![Slack notifications](docs/slack.png)

## Tech stack

| Area | Tools |
|---|---|
| CI/CD | Jenkins multibranch pipeline, shared library |
| Code quality | SonarQube Community Build |
| Security | Trivy image scan |
| Containers | Docker, Amazon ECR, Amazon ECS |
| Notifications | Slack |

## Branching strategy

| Branch | What runs |
|---|---|
| `feature/*` | Tests, image build, Trivy scan |
| `develop` | Tests, SonarQube and quality gate, build, scan, push, **deploy to staging** |
| `main` | Tests, manual approval, **deploy to production** |

Changes move from `feature/*` to `develop` to `main` through pull requests. Merges into `main` must use a **merge commit**.

## Key design decisions

- **Build once, deploy many:** production deploys the image that was built, scanned and run in staging.
- **Traceable images:** each image is tagged with its short Git commit ID.
- **Ephemeral agents:** every build runs in a fresh ECS container.
- **Fail early:** a failed quality gate or a fixable critical vulnerability stops the pipeline.
- **Safe deployments:** the ECS circuit breaker rolls back a failed release, and the pipeline reports it as failed.
- **Reusable steps:** ECR push, ECS deploy and notifications live in [jenkins-shared-library](https://github.com/Kairos5634/jenkins-shared-library).

## Repository structure

```
├── Jenkinsfile                 # Pipeline definition
├── Dockerfile                  # App image
├── agent/Dockerfile            # Jenkins build agent image
├── ecs/taskdef.json            # ECS task definition template
├── sonar-project.properties    # SonarQube settings
├── src/                        # App code
└── test/                       # Unit tests
```

## Run locally

```bash
npm install
npm test
npm start      # http://localhost:3000  (health check: /health)
```

## Infrastructure needed

- Jenkins on EC2 with the GitHub Branch Source, Amazon ECS, SonarQube Scanner and Slack Notification plugins
- An ECS cluster on EC2 for build agents, and a Fargate cluster with `staging` and `prod` services
- A SonarQube server, two ECR repositories and a CloudWatch log group
- IAM roles for the EC2 instances and ECS task execution

## Challenges solved

| Problem | Cause and fix |
|---|---|
| Agent stayed offline | ECR permission was missing, then the inbound agent port was disabled |
| Quality gate timed out | SonarQube webhook pointed to the wrong IP |
| ECR push did nothing | The library call was quoted as a string |

## Limitations and next steps

- Infrastructure was created by hand. Next: Terraform.
- No load balancer or HTTPS. Next: ALB with a domain and certificate.
- Controller and agents share an IAM role. Next: separate least-privilege roles.
- Agents mount the Docker socket. Next: a rootless image builder.
