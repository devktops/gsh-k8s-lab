# DevKTOps Kubernetes Lab

A hands-on Kubernetes fundamentals lab that runs entirely in the browser via
[Google Cloud Shell](https://cloud.google.com/shell). No local tooling required —
a lightweight k3s cluster starts automatically inside Docker.

## Start the lab

Click the button below — Cloud Shell will clone the repo and open the step-by-step tutorial automatically:

[![Open in Cloud Shell](https://gstatic.com/cloudssh/images/open-btn.svg)](https://console.cloud.google.com/cloudshell/open?cloudshell_git_repo=https://github.com/devktops/gsh-k8s-lab.git&cloudshell_tutorial=tutorial.md)

Or run directly from Cloud Shell without the tutorial:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/devktops/gsh-k8s-lab/master/run.sh)
```

When the banner says **"Lab environment is ready!"**:
1. Click **Web Preview** (top-right toolbar) → **Preview on port 8080**
2. Enter the access token provided by your instructor

> ⏱ k3s takes ~60 seconds to initialise on first run.

## Lab tasks

| # | Title                  | Points |
|---|------------------------|--------|
| 1 | Create a Namespace     | 10     |
| 2 | Run a Pod              | 20     |
| 3 | Create a Deployment    | 25     |
| 4 | Expose with a Service  | 25     |
| 5 | Create a ConfigMap     | 20     |
|   | **Total**              | **100**|

## Stop the lab

```bash
cd ~/.devktops-k8s-lab && docker compose down --volumes
```
