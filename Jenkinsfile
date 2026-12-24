pipeline {
    agent { label 'ecs-agent' }

    stages {
        stage('Install') {
            steps { sh 'npm ci' }
        }
        stage('Test') {
            steps { sh 'npm test' }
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
