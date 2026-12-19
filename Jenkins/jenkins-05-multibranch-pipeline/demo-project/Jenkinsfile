pipeline {
    agent any

    tools {
        // Configure a NodeJS installation named "NodeJS-18" in Jenkins
        // (Manage Jenkins → Tools), or remove this block and use Node/npm
        // already available on the agent.
        nodejs 'NodeJS-18'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Install Dependencies') {
            steps {
                sh 'npm install'
            }
        }

        stage('Test') {
            steps {
                sh 'npm test'
            }
        }

        stage('Run Application Check') {
            steps {
                sh 'node src/index.js'
            }
        }
    }

    post {
        always {
            echo "Multibranch build finished for: ${env.BRANCH_NAME}"
        }
        success {
            echo 'Build and tests completed successfully.'
        }
        failure {
            echo 'Build failed. Review the stage logs.'
        }
    }
}
