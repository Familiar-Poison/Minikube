pipeline {
    agent {
        kubernetes {
            yaml """
apiVersion: v1
kind: Pod
spec:
  containers:
  - name: kaniko
    image: gcr.io/kaniko-project/executor:debug
    command:
    - sleep
    args:
    - 99d
    volumeMounts:
    - name: docker-config
      mountPath: /kaniko/.docker
  volumes:
  - name: docker-config
    projected:
      sources:
      - secret:
          name: docker-hub-creds
          items:
          - key: .dockerconfigjson
            path: config.json
"""
        }
    }
    // THIS WAS THE MISSING WRAPPER
    stages { 
        stage('Build & Push Backend') {
            steps {
                container('kaniko') {
                    sh "/kaniko/executor --context ${WORKSPACE}/backend --dockerfile ${WORKSPACE}/backend/Dockerfile --destination familiarpoison/backend:latest"
                }
            }
        }
        stage('Build & Push Frontend') {
            steps {
                container('kaniko') {
                    sh "/kaniko/executor --context ${WORKSPACE}/frontend --dockerfile ${WORKSPACE}/frontend/Dockerfile --destination familiarpoison/frontend:latest"
                }
            }
        }
    } 
}