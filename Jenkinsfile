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
    stages {
        stage('Build & Push Backend') {
            steps {
                container('kaniko') {
                    // This builds the backend folder and pushes it
                    sh "/kaniko/executor --context dir://backend --dockerfile backend/Dockerfile --destination your-username/backend:latest"
                }
            }
        }
        stage('Build & Push Frontend') {
            steps {
                container('kaniko') {
                    // This builds the frontend folder and pushes it
                    sh "/kaniko/executor --context dir://frontend --dockerfile frontend/Dockerfile --destination your-username/frontend:latest"
                }
            }
        }
    }
}