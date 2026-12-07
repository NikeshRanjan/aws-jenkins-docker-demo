
pipeline {

    agent any

    environment {
        AWS_REGION = 'ap-south-1'
        ECR_REPOSITORY = 'devops-demo'
        APP_NAME = 'devops-demo'
    }

    stages {

        stage('Checkout Source Code') {
            steps {
                echo 'Downloading application source code'
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image'

                sh '''
                    docker build \
                    -t ${APP_NAME}:${BUILD_NUMBER} .
                '''
            }
        }

        stage('Authenticate with AWS ECR') {
            steps {
                echo 'Authenticating with AWS'

                sh '''
                    aws sts get-caller-identity

                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                    --query Account --output text)

                    ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                    aws ecr get-login-password \
                    --region ${AWS_REGION} | \
                    docker login \
                    --username AWS \
                    --password-stdin ${ECR_REGISTRY}
                '''
            }
        }

        stage('Push Image to ECR') {
            steps {
                echo 'Uploading Docker image to ECR'

                sh '''
                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                    --query Account --output text)

                    ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                    docker tag \
                    ${APP_NAME}:${BUILD_NUMBER} \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:${BUILD_NUMBER}

                    docker push \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:${BUILD_NUMBER}

                    docker tag \
                    ${APP_NAME}:${BUILD_NUMBER} \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:latest

                    docker push \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:latest
                '''
            }
        }

        stage('Pull Image from ECR') {
            steps {
                echo 'Downloading image from ECR'

                sh '''
                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                    --query Account --output text)

                    ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                    docker pull \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:${BUILD_NUMBER}
                '''
            }
        }

        stage('Deploy Application') {
            steps {
                echo 'Deploying application container'

                sh '''
                    AWS_ACCOUNT_ID=$(aws sts get-caller-identity \
                    --query Account --output text)

                    ECR_REGISTRY="${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"

                    docker rm -f ${APP_NAME} || true

                    docker run -d \
                    --name ${APP_NAME} \
                    --restart unless-stopped \
                    -p 80:80 \
                    ${ECR_REGISTRY}/${ECR_REPOSITORY}:${BUILD_NUMBER}
                '''
            }
        }

    }

    post {
        success {
            echo 'CI/CD Pipeline completed successfully!'
        }

        failure {
            echo 'CI/CD Pipeline failed. Check Jenkins console output.'
        }
    }
}
