# Flow Automate DevOps Assignment
**Submitted by: Arveti Ganesh**

This repository contains the complete DevOps solution for deploying a Node.js backend API on AWS EC2 (Ubuntu 24.04) with MongoDB integration and a Bitbucket CI/CD pipeline.

##  Live Verification
**Endpoint URL:** [http://3.82.74.116/mongo](http://3.82.74.116/mongo)

## Project Showcase

### 1. Database Connection Status
The application successfully connects to the local MongoDB instance. The screenshot below confirms the `/mongo` health check is passing.
![Database Connection](screenshots/Screenshot 2026-04-02 191007.png)

### 2. CI/CD Pipeline Status
Successful deployment history via Bitbucket Pipelines, showing automated SSH deployment and PM2 process management.

![Pipeline Details](screenshots/Screenshot%202026-04-02%20190733.png) ![Execution History](screenshots/Screenshot%202026-04-02%20190744.png)

### 3. Nginx Reverse Proxy
Verification that Nginx is correctly routing traffic from Port 80 to the application.
![Browser Output](screenshots/Screenshot 2026-04-02 190720.png)

---

##  Contents

- `userdata.sh` — **EC2 User Data bootstrap script for Ubuntu 24.04.** Installs Nginx, Node.js 18, PM2, and MongoDB 8.0. It clones the app, handles directory permissions, starts the service with lowercase environment variables (`mongo_uri`), and configures Nginx as a reverse proxy.

- `bitbucket-pipelines.yml` — **CI/CD pipeline.** Automates deployment on every push to the `main` branch. It securely SSHes into the instance, pulls the latest code, runs `npm install`, and gracefully restarts the app via PM2 with `--update-env`.

---

##  Security & Configuration

### SSH Key Security
The private key is stored as a **secured** Bitbucket Repository Variable (`SSH_PRIVATE_KEY`). It is written to a temporary file during the pipeline execution and deleted immediately after—ensuring it is never stored in the repository.

### Required Repository Variables
To run this pipeline, the following variables must be configured in Bitbucket Repository Settings:

| Variable | Description | Secured? |
|---|---|---|
| `SSH_PRIVATE_KEY` | EC2 SSH private key (.pem content) | **Yes** |
| `EC2_HOST` | EC2 public IP (3.82.74.116) | No |
| `EC2_USER` | SSH user (ubuntu) | No |

---
*Note: This repository was updated on April 2, 2026, to verify final pipeline activation.*