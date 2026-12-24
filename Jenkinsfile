// Arquivo: paranauelabs/Jenkinsfile
properties([
    parameters([
        choice(name: 'TOOL', choices: ['terraform', 'opentofu'], description: 'Qual ferramenta de IaC?'),
        choice(name: 'CLOUD', choices: ['aws', 'azure', 'gcp'], description: 'Qual cloud?'),
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'prod'], description: 'Qual ambiente?'),
        choice(name: 'ACTION', choices: ['deploy', 'destroy', 'drift'], description: 'Qual ação?')
    ])
])

node {
    load '01-iac-railways/jenkins/Jenkinsfile'
}