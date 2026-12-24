pipeline {
    agent { label 'ecs-agent' }

    environment {
   	REGISTRY = '060459035694.dkr.ecr.us-east-1.amazonaws.com'
   	IMAGE    = "${REGISTRY}/cicd-demo-app:${env.GIT_COMMIT.take(7)}"
    }

    stages {
        stage('Install') {
            steps { 
                sh 'npm ci' 
                }
        }
        
        stage('Test') {
            steps {
                sh 'node --test --experimental-test-coverage --test-reporter=spec --test-reporter-destination=stdout --test-reporter=lcov --test-reporter-destination=lcov.info'
                }
        }
        stage('SonarQube') {
            when { branch 'develop' }
            steps {
                withSonarQubeEnv('sonarqube') {
                    sh "${tool 'sonar-scanner'}/bin/sonar-scanner"
                    }
                }
        }
        stage('Quality Gate') {
             when { branch 'develop' }
             steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                    }
                }
        }

       stage('Build Image') {
            steps { sh 'docker build -t $IMAGE .' }
        }

       stage('Trivy Scan') {
            steps {
                sh 'docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.76.2 image --severity CRITICAL --ignore-unfixed --exit-code 1 $IMAGE'
            }
       }

       stage('Push to ECR') {
            when { anyOf { branch 'develop'; branch 'main' } }
            steps {
                sh 'aws ecr get-login-password --region us-east-1 | docker login -u AWS --password-stdin $REGISTRY'
                sh 'docker push $IMAGE'
            }
       }

        stage('Staging') {
            when { branch 'develop' }
            steps { echo 'Deploy to staging (Step 7)' }
        }
        stage('Production') {
            when { branch 'main' }
            steps { echo 'Deploy to production (Step 7)' }
        }
    }
}



