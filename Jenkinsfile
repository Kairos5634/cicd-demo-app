pipeline {
    agent { label 'ecs-agent' }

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



