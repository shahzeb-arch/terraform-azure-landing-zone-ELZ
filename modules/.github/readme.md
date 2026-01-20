| Layer        | Tool                        | Why                  |
| ------------ | --------------------------- | -------------------- |
| Code Quality | ESLint / Flake8             | Bad code block       |
| Unit Test    | pytest / npm test           | Break early          |
| SAST         | Semgrep                     | Code vulnerability   |
| Secrets      | Gitleaks                    | Password/API leak    |
| Dependency   | Trivy (fs)                  | CVE in libs          |
| Dockerfile   | Hadolint                    | Bad Docker practices |
| Image Scan   | Trivy (image)               | Container CVE        |
| Runtime      | Kubernetes Security Context | Pod hardening        |

Code Push / PR
   |
   v
CODE QUALITY (Lint + Unit Test)
   |
   v
SECURITY (SAST + Secrets + Dependency)
   |
   v
CONTAINER SECURITY (Dockerfile + Image)
   |
   v
BUILD & PUSH IMAGE
   |
   v
RUNTIME SECURITY CHECK
   |
   v
DEPLOY TO AKS
🔐 Kubernetes Runtime Security (MANDATORY)

Your deployment.yml MUST contain:

securityContext:
  runAsNonRoot: true
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
✔ Code quality
✔ SAST
✔ Secrets
✔ Container scan
✔ DAST (Live attack)
✔ Secure AKS deploy