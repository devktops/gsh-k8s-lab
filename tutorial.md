# DevKTOps Kubernetes Lab

<img src="https://raw.githubusercontent.com/devktops/gsh-k8s-lab/master/banner.png" width="100%" alt="DevKTOps Kubernetes Lab">

Welcome to the **Kubernetes Fundamentals Lab** by DevKTOps!

In this lab you will practise the core Kubernetes skills every engineer needs:
- Creating and managing Namespaces
- Running Pods and understanding the container lifecycle
- Deploying apps with Deployments and scaling replicas
- Exposing workloads with Services
- Managing configuration with ConfigMaps

**Lab details**
- 5 tasks · 100 points total
- Estimated time: 30–45 minutes
- A lightweight k3s Kubernetes cluster starts automatically — no local tooling needed

Click **Start** to begin.

---

## Make the script executable

The lab is launched by a single shell script that starts a k3s Kubernetes cluster and all supporting services.

First, give the script execute permission:

```bash
chmod +x ~/cloudshell_open/gsh-k8s-lab/run.sh
```

---

## Start the lab

Run the setup script:

```bash
bash ~/cloudshell_open/gsh-k8s-lab/run.sh
```

The script will:
1. Pull the lab Docker images
2. Start a k3s Kubernetes cluster inside Docker
3. Start the portal, kubectl terminal, and grading API
4. Wait until everything is healthy

Watch for the **"Lab environment is ready!"** banner before moving on.

> ⏱ k3s takes ~60 seconds to initialise on first run. Total setup is 2–4 minutes.

---

## Open the lab UI

Once you see the ready banner:

1. Click the **Web Preview** button (⊞ eye icon, top-right of the Cloud Shell toolbar)
2. Select **Preview on port 8080**

A new browser tab will open with the Kubernetes lab dashboard.

---

## Enter your access token

On the login screen, paste the **access token** provided by your instructor and click **Enter Lab**.

> If you don't have a token, ask your instructor — the lab dashboard won't open without it.

---

## Complete the tasks

The sidebar lists all 5 tasks. Select a task to read the requirements, then use the **terminal panel** on the right to run `kubectl` commands.

The `k` alias is available as a shortcut for `kubectl`.

When you think you've completed a task, click **Check Task**. You'll get instant feedback.

> **Hints** are available for each task at a cost of −10 points. Use them if you're stuck!

---

## Stop the lab

When you're done, clean up all containers and volumes:

```bash
cd ~/.devktops-k8s-lab && docker compose down --volumes
```

> This removes the k3s cluster and all lab containers. Your Cloud Shell environment is untouched.

---

## You're all set!

Head back to the terminal, run the script, and start working through the tasks.

Good luck! ☸️
