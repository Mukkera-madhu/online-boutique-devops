pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        timeout(time: 30, unit: 'MINUTES')
        skipDefaultCheckout()
    }

    parameters {
        booleanParam(
            name: 'PUBLISH_TO_ECR',
            defaultValue: false,
            description: 'Publish tested Docker images to Amazon ECR'
        )
        booleanParam(
            name: 'TEST_ROLLBACK',
            defaultValue: false,
            description: 'Simulate a frontend deployment failure to test automatic rollback'
        )
    }

    environment {
        COMPOSE_PROJECT_NAME = "boutique-ci-${BUILD_NUMBER}"
        AWS_REGION = 'eu-west-1'
        AWS_ACCOUNT_ID = '842761392124'
        ECR_REGISTRY = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        AWS_PAGER = ''
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
                sh 'git log -1 --oneline'

                script {
                    env.GIT_SHORT_SHA = sh(
                        script: 'git rev-parse --short HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = "${env.GIT_SHORT_SHA}-${env.BUILD_NUMBER}"
                }

                echo "Image version: ${env.IMAGE_TAG}"
            }
        }

        stage('Validate Configuration') {
            steps {
                sh '''
                    set -e
                    docker version
                    docker compose version
                    aws --version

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

        stage('Trivy Security Scan') {
            steps {
                sh '''
                    set -eu

                    rm -rf trivy-reports
                    mkdir -p trivy-reports

                    export TRIVY_CACHE_DIR=/var/jenkins_home/.cache/trivy

                    SERVICES="
                        emailservice
                        recommendationservice
                        productcatalogservice
                        paymentservice
                        currencyservice
                        shippingservice
                        checkoutservice
                        cartservice
                        adservice
                        frontend
                        loadgenerator
                    "

                    SECURITY_FAILED=0

                    for SERVICE in $SERVICES; do

                        IMAGE="online-boutique/$SERVICE:v1"

                        echo "Scanning $IMAGE..."

                        trivy image \
                            --image-src docker \
                            --scanners vuln \
                            --severity HIGH,CRITICAL \
                            --format table \
                            --exit-code 0 \
                            --timeout 5m \
                            --output "trivy-reports/$SERVICE.txt" \
                            "$IMAGE"

                        cat "trivy-reports/$SERVICE.txt"

                        trivy image \
                            --image-src docker \
                            --scanners vuln \
                            --severity CRITICAL \
                            --exit-code 10 \
                            --timeout 5m \
                            "$IMAGE" || {
                                STATUS=$?
                                if [ "$STATUS" -eq 10 ]; then
                                    SECURITY_FAILED=1
                                else
                                    exit "$STATUS"
                                fi
                            }

                    done

                    if [ "$SECURITY_FAILED" -ne 0 ]; then
                        echo "Security gate FAILED: CRITICAL vulnerabilities detected."
                        exit 1
                    fi

                    echo "Security gate PASSED: No CRITICAL vulnerabilities detected."
                '''
            }

            post {
                always {
                    archiveArtifacts artifacts: 'trivy-reports/*.txt',
                                     allowEmptyArchive: true
                }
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

        stage('Publish Images to ECR') {
            when {
                expression {
                    return params.PUBLISH_TO_ECR && !params.TEST_ROLLBACK
                }
            }

            steps {
                withCredentials([
                    string(
                        credentialsId: 'aws-ecr-access-key',
                        variable: 'AWS_ACCESS_KEY_ID'
                    ),
                    string(
                        credentialsId: 'aws-ecr-secret-key',
                        variable: 'AWS_SECRET_ACCESS_KEY'
                    ),
                    string(
                        credentialsId: 'aws-ecr-session-token',
                        variable: 'AWS_SESSION_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu

                        export DOCKER_CONFIG="$(mktemp -d)"

                        cleanup_registry() {
                            docker logout "$ECR_REGISTRY" >/dev/null 2>&1 || true
                            rm -rf "$DOCKER_CONFIG"
                        }

                        trap cleanup_registry EXIT

                        echo "Verifying AWS identity..."

                        CALLER_ARN=$(aws sts get-caller-identity \
                            --query Arn --output text)

                        case "$CALLER_ARN" in
                            arn:aws:sts::${AWS_ACCOUNT_ID}:assumed-role/OnlineBoutiqueJenkinsECRRole/*)
                                echo "Restricted ECR publishing role verified"
                                ;;
                            *)
                                echo "Unexpected AWS identity"
                                exit 1
                                ;;
                        esac

                        echo "Authenticating with Amazon ECR..."

                        ECR_PASSWORD=$(aws ecr get-login-password \
                            --region "$AWS_REGION")

                        printf '%s' "$ECR_PASSWORD" | docker login \
                            --username AWS \
                            --password-stdin "$ECR_REGISTRY"

                        unset ECR_PASSWORD

                        SERVICES="
                            emailservice
                            recommendationservice
                            productcatalogservice
                            paymentservice
                            currencyservice
                            shippingservice
                            checkoutservice
                            cartservice
                            adservice
                            frontend
                            loadgenerator
                        "

                        : > published-images.txt

                        for SERVICE in $SERVICES; do

                            LOCAL_IMAGE="online-boutique/$SERVICE:v1"
                            REMOTE_IMAGE="$ECR_REGISTRY/online-boutique/$SERVICE:$IMAGE_TAG"

                            echo "Publishing $SERVICE..."

                            docker tag "$LOCAL_IMAGE" "$REMOTE_IMAGE"
                            docker push "$REMOTE_IMAGE"

                            DIGEST=$(aws ecr describe-images \
                                --repository-name "online-boutique/$SERVICE" \
                                --image-ids "imageTag=$IMAGE_TAG" \
                                --region "$AWS_REGION" \
                                --query 'imageDetails[0].imageDigest' \
                                --output text)

                            case "$DIGEST" in
                                sha256:*)
                                    echo "$REMOTE_IMAGE $DIGEST" >> published-images.txt
                                    echo "$SERVICE verified: $DIGEST"
                                    ;;
                                *)
                                    echo "Image verification failed for $SERVICE"
                                    exit 1
                                    ;;
                            esac

                        done

                        echo "All 11 images published and verified."
                    '''
                }

                archiveArtifacts artifacts: 'published-images.txt',
                                 allowEmptyArchive: false
            }
        }
        stage('Deploy to Amazon EKS') {
            when {
                expression {
                    return params.PUBLISH_TO_ECR || params.TEST_ROLLBACK
                }
            }

            steps {
                withCredentials([
                    string(
                        credentialsId: 'aws-ecr-access-key',
                        variable: 'AWS_ACCESS_KEY_ID'
                    ),
                    string(
                        credentialsId: 'aws-ecr-secret-key',
                        variable: 'AWS_SECRET_ACCESS_KEY'
                    ),
                    string(
                        credentialsId: 'aws-ecr-session-token',
                        variable: 'AWS_SESSION_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu

                        export KUBECONFIG="$(mktemp)"
                        trap 'rm -f "$KUBECONFIG"' EXIT

                        aws eks update-kubeconfig \
                            --region "$AWS_REGION" \
                            --name online-boutique-dev-eks

                        echo "Verifying deployment permissions..."

                        kubectl auth can-i patch deployments \
                            -n online-boutique

                        kubectl get deployments \
                            -n online-boutique

                        SERVICES="
                            emailservice
                            recommendationservice
                            productcatalogservice
                            paymentservice
                            currencyservice
                            shippingservice
                            checkoutservice
                            cartservice
                            adservice
                            frontend
                        "


                        if [ "${TEST_ROLLBACK:-false}" = "true" ]; then
                            SERVICES="frontend"
                            kubectl rollout status deployment/frontend -n online-boutique --timeout=60s
                        fi

                        PREVIOUS_IMAGES="$(mktemp)"
                        trap 'rm -f "$KUBECONFIG" "$PREVIOUS_IMAGES"' EXIT

                        echo "Saving previous image versions..."

                        for SERVICE in $SERVICES; do
                            OLD_IMAGE=$(kubectl get deployment "$SERVICE" \
                                -n online-boutique \
                                -o jsonpath='{.spec.template.spec.containers[0].image}')

                            test -n "$OLD_IMAGE"
                            printf '%s %s\\n' "$SERVICE" "$OLD_IMAGE" >> "$PREVIOUS_IMAGES"
                        done

                        rollback() {
                            echo "Deployment failed. Restoring previous images..."

                            ROLLBACK_FAILED=0

                            while read -r SERVICE OLD_IMAGE; do
                                kubectl set image deployment/"$SERVICE" \
                                    "$SERVICE=$OLD_IMAGE" \
                                    -n online-boutique || ROLLBACK_FAILED=1
                            done < "$PREVIOUS_IMAGES"

                            for SERVICE in $SERVICES; do
                                kubectl rollout status deployment/"$SERVICE" \
                                    -n online-boutique \
                                    --timeout=120s || ROLLBACK_FAILED=1
                            done

                            if [ "$ROLLBACK_FAILED" -eq 0 ]; then
                                echo "Automatic rollback completed successfully."
                            else
                                echo "Rollback incomplete. Manual intervention required."
                            fi

                            exit 1
                        }

                        echo "Deploying version: $IMAGE_TAG"

                        for SERVICE in $SERVICES; do
                            TARGET_IMAGE="$ECR_REGISTRY/online-boutique/$SERVICE:$IMAGE_TAG"
                            if [ "${TEST_ROLLBACK:-false}" = "true" ]; then
                                TARGET_IMAGE="$ECR_REGISTRY/online-boutique/frontend:rollback-test-invalid-$BUILD_NUMBER"
                                echo "Simulating frontend deployment failure..."
                            fi
                            kubectl set image deployment/"$SERVICE" \
                                "$SERVICE=$TARGET_IMAGE" \
                                -n online-boutique || rollback
                        done

                        echo "Verifying rolling updates..."

                        for SERVICE in $SERVICES; do
                            kubectl rollout status deployment/"$SERVICE" \
                                -n online-boutique \
                                --timeout=120s || rollback
                        done

                        if [ "${TEST_ROLLBACK:-false}" = "true" ]; then
                            echo "Unexpected successful rollout of test image; restoring baseline."
                            rollback
                        fi

                        kubectl get pods -n online-boutique
                        kubectl get deployments -n online-boutique

                        echo "EKS deployment completed successfully!"
                    '''
                }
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

