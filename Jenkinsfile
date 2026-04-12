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
    stage('Build & Push Backend') {
        steps {
            container('kaniko') {
                // We add ${WORKSPACE}/ before every path
                sh "/kaniko/executor --context ${WORKSPACE}/backend --dockerfile ${WORKSPACE}/backend/Dockerfile --destination your-username/backend:latest"
            }
        }
    }
    stage('Build & Push Frontend') {
        steps {
            container('kaniko') {
                sh "/kaniko/executor --context ${WORKSPACE}/frontend --dockerfile ${WORKSPACE}/frontend/Dockerfile --destination your-username/frontend:latest"
            }
        }
    }
}

