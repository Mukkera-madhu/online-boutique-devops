
pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        skipDefaultCheckout()
    }

    environment {
        COMPOSE_PROJECT_NAME = "boutique-ci-${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'
            }
        }

        stage('Validate Configuration') {
            steps {
                sh '''
                    docker version
                    docker compose version

                    sed 's/127.0.0.1:8081:8080/127.0.0.1::8080/g' \
                        compose.yaml > compose.ci.yaml

                    docker compose -f compose.ci.yaml \
                        --profile testing config --quiet
                '''
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                    docker compose -f compose.ci.yaml \
                        --profile testing build
                '''
            }
        }

        stage('Deploy Test Environment') {
            steps {
                sh '''
                    docker compose -f compose.ci.yaml up -d
                    docker compose -f compose.ci.yaml ps
                '''
            }
        }

        stage('Health Checks') {
            steps {
                retry(6) {
                    sh '''
                        sleep 10

                        docker compose -f compose.ci.yaml exec -T \
                            recommendationservice python - <<'PYTHON'
import grpc
from grpc_health.v1 import health_pb2, health_pb2_grpc

services = [
    "emailservice:8080",
    "productcatalogservice:3550",
    "recommendationservice:8080",
    "paymentservice:50051",
    "currencyservice:7000",
    "shippingservice:50051",
    "cartservice:7070",
    "checkoutservice:5050",
    "adservice:9555"
]

for service in services:
    with grpc.insecure_channel(service) as channel:
        stub = health_pb2_grpc.HealthStub(channel)
        response = stub.Check(
            health_pb2.HealthCheckRequest(),
            timeout=5
        )

        status = health_pb2.HealthCheckResponse.ServingStatus.Name(
            response.status
        )

        print(f"{service}: {status}")

        if status != "SERVING":
            raise RuntimeError(f"{service} is unhealthy")

print("All backend health checks passed.")
PYTHON

                        docker compose -f compose.ci.yaml exec -T \
                            redis-cart redis-cli ping | grep -x PONG

                        docker compose -f compose.ci.yaml exec -T \
                            recommendationservice python -c "import urllib.request; print(urllib.request.urlopen('http://frontend:8080/_healthz', timeout=5).read().decode())"
                    '''
                }
            }
        }

        stage('Load Testing') {
            steps {
                sh '''
                    docker compose -f compose.ci.yaml \
                        --profile testing run --rm --no-deps \
                        -e USERS=10 \
                        -e RATE=1 \
                        -e RUN_TIME=2m \
                        loadgenerator
                '''
            }
        }
    }

    post {
        always {
            sh '''
                if [ -f compose.ci.yaml ]; then
                    docker compose -f compose.ci.yaml logs \
                        --no-color > integration-test.log

                    docker compose -f compose.ci.yaml \
                        --profile testing down -v --remove-orphans
                fi
            '''

            archiveArtifacts artifacts: 'integration-test.log',
                             allowEmptyArchive: true
        }

        success {
            echo 'CI pipeline completed successfully!'
        }

        failure {
            echo 'CI pipeline failed. Check the console output.'
        }
    }
}
