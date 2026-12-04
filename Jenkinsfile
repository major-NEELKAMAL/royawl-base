pipeline {
  agent any

  triggers {
    githubPush()
  }

  environment {
    IMAGE_NAME = "com.aryanlab.royawl/royawl-base:latest"
    REMOTE_IP = credentials('test-server-ip')
    SSH_CRED_ID = "test-server-ssh-key"
    SSH_USER = "ubuntu"
    BUILD_DIR = "/home/ubuntu/build/royawl-base"
  }

  stages {
    stage('Production Guard') {
      when {
        anyOf {
          branch 'main'
          expression { env.GIT_BRANCH == 'origin/main' }
          triggeredBy 'UserIdCause'
        }
      }
      stages {
        stage('Prepare') {
          steps {
            checkout scm
          }
        }

        // Jenkins (AWS) is arm64 and the server is x86_64; qemu emulation crashed before,
        // so the base image is built natively on the server, where the service images
        // (royawl-api, royawl-job) are built FROM it.
        stage('Docker Image Create (on server)') {
          steps {
            sshagent(credentials: ["${env.SSH_CRED_ID}"]) {
              sh "ssh -o StrictHostKeyChecking=no ${SSH_USER}@${REMOTE_IP} 'rm -rf ${BUILD_DIR} && mkdir -p ${BUILD_DIR}'"
              sh "scp -o StrictHostKeyChecking=no Dockerfile ${SSH_USER}@${REMOTE_IP}:${BUILD_DIR}/Dockerfile"
              // --pull fetches the latest eclipse-temurin:21-jdk instead of a cached copy
              sh "ssh -o StrictHostKeyChecking=no ${SSH_USER}@${REMOTE_IP} 'docker build --pull -t ${IMAGE_NAME} ${BUILD_DIR}'"
            }
          }
        }

        stage('Verify Base Image') {
          steps {
            sshagent(credentials: ["${env.SSH_CRED_ID}"]) {
              // Fails the build if any tool required by downstream services is missing
              sh """
                ssh -T -o StrictHostKeyChecking=no ${SSH_USER}@${REMOTE_IP} << 'EOF'
                  set -e
                  docker run --rm --entrypoint sh ${IMAGE_NAME} -c '
                    set -e
                    java -version
                    mysqldump --version
                    ffmpeg -version | head -n 1
                    ls /usr/lib/jni/libopencv_java*.so
                  '
                  # Removes leftover intermediate layers without affecting tagged images
                  docker image prune -f
EOF
              """
            }
          }
        }
      }
    }
  }

  post {
    failure { echo "Base image creation failed!" }
    success { echo "Base image updated successfully." }
  }
}
