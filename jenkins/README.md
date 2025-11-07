# Jenkins dengan Git Integration

Docker Compose setup untuk Jenkins yang sudah dilengkapi dengan Git client untuk pull code dari repository eksternal.

## Services

### Jenkins (Port 8080)
- Master server dengan Configuration as Code
- Web UI: http://localhost:8080
- Agent port: 50000
- Sudah include Git client dan plugin Git

### Jenkins Agent
- Inbound agent untuk menjalankan builds
- Terhubung ke Jenkins master

## Git Support

Jenkins ini sudah dilengkapi dengan:
- **Git CLI** - untuk clone/pull repository
- **Git Plugin** - Jenkins plugin untuk Git integration
- **GitHub Plugin** - integrasi dengan GitHub
- **GitLab Plugin** - integrasi dengan GitLab
- **Bitbucket Plugin** - integrasi dengan Bitbucket
- **Credentials Plugin** - untuk menyimpan SSH keys atau tokens

## Cara Menggunakan

### 1. Jalankan Services
```bash
docker-compose up -d
```

### 2. Setup Git Credentials di Jenkins

#### Untuk Public Repository (HTTPS):
Bisa langsung gunakan URL repository tanpa credentials.

#### Untuk Private Repository (HTTPS with Token):
1. Buka Jenkins → Manage Jenkins → Credentials
2. Add Credentials → Username with password
   - Username: your-username
   - Password: your-personal-access-token
   - ID: git-credentials (atau nama lain)

#### Untuk Private Repository (SSH):
1. Generate SSH key pair:
   ```bash
   ssh-keygen -t rsa -b 4096 -C "jenkins@example.com"
   ```
2. Tambahkan public key ke Git provider (GitHub/GitLab/Bitbucket)
3. Buka Jenkins → Manage Jenkins → Credentials
4. Add Credentials → SSH Username with private key
   - Username: git
   - Private Key: paste your private key
   - ID: git-ssh (atau nama lain)

### 3. Contoh Jenkinsfile untuk Pull Code

```groovy
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                // Untuk public repository
                git url: 'https://github.com/username/repo.git', branch: 'main'

                // Atau untuk private repository dengan credentials
                git url: 'https://github.com/username/repo.git',
                    branch: 'main',
                    credentialsId: 'git-credentials'
            }
        }

        stage('Build') {
            steps {
                sh 'echo "Building..."'
                // Your build commands here
            }
        }
    }
}
```

### 4. Contoh dengan Multiple Repositories

```groovy
pipeline {
    agent any

    stages {
        stage('Checkout Multiple Repos') {
            steps {
                dir('repo1') {
                    git url: 'https://github.com/user/repo1.git', branch: 'main'
                }
                dir('repo2') {
                    git url: 'https://gitlab.com/user/repo2.git',
                        branch: 'develop',
                        credentialsId: 'gitlab-credentials'
                }
            }
        }
    }
}
```

## Supported Git Providers

Jenkins dapat pull code dari:
- GitHub (github.com)
- GitLab (gitlab.com atau self-hosted)
- Bitbucket (bitbucket.org atau self-hosted)
- Azure DevOps
- Gitea
- Gogs
- Atau Git server lainnya (HTTPS atau SSH)

## Troubleshooting

### SSH Host Key Verification
Jika menggunakan SSH dan mendapat error "Host key verification failed":

```bash
# Masuk ke container Jenkins
docker exec -it jenkins-master bash

# Tambahkan host ke known_hosts
ssh-keyscan github.com >> ~/.ssh/known_hosts
ssh-keyscan gitlab.com >> ~/.ssh/known_hosts
ssh-keyscan bitbucket.org >> ~/.ssh/known_hosts
```

### Git Command Not Found
Jika git command tidak ditemukan, rebuild image:
```bash
docker-compose build --no-cache
docker-compose up -d
```

## Volumes

Data disimpan di Docker volume:
- `jenkins_home`: Jenkins data, configuration, dan credentials

## Network

Services terhubung dalam network `jenkins-network`.
