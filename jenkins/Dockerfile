# Custom Jenkins Dockerfile
FROM jenkins/jenkins:lts-jdk17

USER root

# Install Docker CLI and Git
RUN apt-get update && apt-get install -y \
    docker.io \
    docker-compose \
    git \
    && rm -rf /var/lib/apt/lists/*

# Install additional tools
RUN curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl" \
    && chmod +x kubectl \
    && mv kubectl /usr/local/bin/

USER jenkins

# Pre-install essential plugins
RUN jenkins-plugin-cli --plugins \
    docker-workflow \
    docker-plugin \
    kubernetes \
    git \
    git-client \
    github \
    github-branch-source \
    gitlab-plugin \
    bitbucket \
    credentials \
    credentials-binding \
    pipeline-stage-view \
    configuration-as-code \
    job-dsl