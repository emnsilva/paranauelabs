// Arquivo: 01-iac-railways/jenkins/Jenkinsfile

def tool    = params.TOOL
def cloud   = params.CLOUD
def envName = params.ENVIRONMENT
def action  = params.ACTION

env.TF_VAR_ENVIRONMENT = envName
env.WORKSPACE_DIR      = "01-iac-railways/live/${cloud}"
env.TG_TOOL            = tool
env.TG_TF_PATH         = (tool == 'terraform' ? 'terraform' : 'tofu')

def creds = []
if (cloud == 'aws') {
    creds = [
        string(credentialsId: 'AWS_ROLE_ARN', variable: 'AWS_ROLE_ARN'),
        file(credentialsId: 'oidc-aws', variable: 'OIDC_TOKEN_FILE')
    ]
} else if (cloud == 'azure') {
    creds = [
        string(credentialsId: 'ARM_CLIENT_ID', variable: 'ARM_CLIENT_ID'),
        string(credentialsId: 'ARM_TENANT_ID', variable: 'ARM_TENANT_ID'),
        string(credentialsId: 'ARM_SUBSCRIPTION_ID', variable: 'ARM_SUBSCRIPTION_ID'),
        string(credentialsId: 'oidc-azure', variable: 'ARM_OIDC_TOKEN')
    ]
} else if (cloud == 'gcp') {
    creds = [
        string(credentialsId: 'GCP_WIF_PROVIDER', variable: 'GCP_WIF_PROVIDER'),
        string(credentialsId: 'GCP_SERVICE_ACCOUNT', variable: 'GCP_SERVICE_ACCOUNT'),
        file(credentialsId: 'oidc-gcp', variable: 'OIDC_TOKEN_FILE')
    ]
}

withCredentials(creds) {
    if (cloud == 'aws') {
        env.AWS_WEB_IDENTITY_TOKEN_FILE = env.OIDC_TOKEN_FILE
    } else if (cloud == 'azure') {
        env.ARM_USE_OIDC = 'true'
    } else if (cloud == 'gcp') {
        sh '''
            set -e
            CLEAN=${GCP_WIF_PROVIDER#//iam.googleapis.com/}
            jq -n \
              --arg aud "//iam.googleapis.com/$CLEAN" \
              --arg tf "$OIDC_TOKEN_FILE" \
              --arg sa "$GCP_SERVICE_ACCOUNT" \
              '{type:"external_account",audience:$aud,subject_token_type:"urn:ietf:params:oauth:token-type:jwt",token_url:"https://sts.googleapis.com/v1/token",credential_source:{file:$tf},service_account_impersonation_url:("https://iamcredentials.googleapis.com/v1/projects/-/serviceAccounts/"+$sa+":generateAccessToken")}' \
              > "$WORKSPACE/gcp-credential.json"
        '''
        env.GOOGLE_APPLICATION_CREDENTIALS = "${env.WORKSPACE}/gcp-credential.json"
    }

    if (action == 'deploy') {
        stage('Validate & SAST') {
            dir(env.WORKSPACE_DIR) {
                sh 'terragrunt init -backend=false'
                sh 'terragrunt validate'
                sh 'tfsec .'
            }
        }
        stage('Plan') {
            dir(env.WORKSPACE_DIR) {
                sh 'terragrunt init'
                sh 'terragrunt plan -out=tfplan'
                sh '$TG_TF_PATH show -json tfplan > tfplan.json'
                sh 'conftest test --policy ../../policies tfplan.json'
            }
        }
        stage('Apply (GMUD)') {
            input message: "Deseja aplicar o deploy no ambiente ${envName}?", ok: "Aplicar"
            dir(env.WORKSPACE_DIR) {
                sh 'terragrunt apply -auto-approve tfplan'
            }
        }
    } else if (action == 'drift') {
        stage('Drift') {
            dir(env.WORKSPACE_DIR) {
                sh '''
                    set +e
                    OUTPUT=$(terragrunt plan -detailed-exitcode -refresh-only 2>&1)
                    EXIT_CODE=$?
                    echo "$OUTPUT"
                    set -e
                    if echo "$OUTPUT" | grep -q "No changes."; then
                      echo "✅ Nenhum drift detectado."
                      exit 0
                    elif [ $EXIT_CODE -eq 2 ]; then
                      echo "🚨 DRIFT REAL DETECTADO!"
                      exit 1
                    elif [ $EXIT_CODE -eq 1 ]; then
                      echo "❌ Erro ao executar o plano."
                      exit 1
                    fi
                '''
            }
        }
    } else if (action == 'destroy') {
        stage('Destroy') {
            dir(env.WORKSPACE_DIR) {
                sh 'terragrunt init'
                sh 'terragrunt destroy -auto-approve'
            }
        }
    }
}