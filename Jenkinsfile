// Arquivo: paranauelabs/Jenkinsfile
// Roteador raiz do repositório.

pipeline {
    agent none

    stages {
        stage('Detect Lab') {
            steps {
                script {
                    echo "Acionando pipeline do laboratório 01-iac-railways..."
                    build job: 'iac-railways-lab', wait: true
                }
            }
        }
    }
}