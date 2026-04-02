# flowautomate-devops

DevOps assignment submission for Flow Automate.

## Contents

- `userdata.sh` — EC2 User Data bootstrap script for Ubuntu 24.04.
  Installs Nginx, Node.js 18, PM2, MongoDB, clones and starts the app,
  and configures Nginx as a reverse proxy on port 80.

- `bitbucket-pipelines.yml` — CI/CD pipeline that SSHes into the EC2
  instance on every push to main, pulls latest code, runs npm install,
  and gracefully restarts the app via PM2.

## SSH Key Security

The private key is stored as a secured Bitbucket Repository Variable
(`SSH_PRIVATE_KEY`). It is written to a temp file during deployment
and deleted immediately after — never stored in the repository.

## Required Repository Variables

| Variable | Description |
|---|---|
| `SSH_PRIVATE_KEY` | EC2 SSH private key (mark as Secured) |
| `EC2_HOST` | EC2 public IP or hostname |
| `EC2_USER` | SSH user (ubuntu) |
```
For testing i am adding this line - to activate pipeline
2nd time testing the pipeline

https://bitbucket.org/ganidynamo/flowautomate-devops