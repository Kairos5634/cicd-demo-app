@Library('shared-lib') _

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
            when { not { branch 'main' } }
            steps { sh 'docker build -t $IMAGE .' }
        }

       stage('Trivy Scan') {
	    when { not { branch 'main' } }
            steps {
                sh 'docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.76.2 image --severity CRITICAL --ignore-unfixed --exit-code 1 $IMAGE'
            }
       }

       stage('Push to ECR') { 
	    when { branch 'develop'}
            steps { script { pushToEcr(env.IMAGE) } } 
       }

       stage('Staging') {
	    when { branch 'develop'}
            steps { script { deployEcs('staging', env.IMAGE) } }
       }

       stage('Production') {
           when {
               beforeInput true
               branch 'main'
           }
           options { timeout(time: 30, unit: 'MINUTES') }
           input { message 'Deploy to production?' }
           steps {
               script {
                   def tag = sh(script: 'git rev-parse HEAD^2 | cut -c1-7', returnStdout: true).trim()
                   deployEcs('prod', "${env.REGISTRY}/cicd-demo-app:${tag}")
               } 
           }
      }
 }
post {
    always {
        script { notifySlack() }
    }
}
}
