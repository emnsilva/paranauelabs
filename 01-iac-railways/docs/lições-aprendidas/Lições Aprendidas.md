# Lição Aprendida: Migração para GitHub Actions, Terragrunt e Desafios Multi-Cloud

## O que aconteceu

Após consolidar a arquitetura no GitLab, decidi migrar a esteira para o GitHub Actions para explorar o ecossistema e testar o Terragrunt como gerenciador de backend remoto (S3, Azure Blob, GCS e OCI Object Storage). O objetivo era fechar a matriz 2x4 (Terraform/OpenTofu x 4 clouds) e documentar as diferenças práticas entre as plataformas de CI/CD e os provedores de nuvem.

## A causa e a solução de cada desafio técnico

### 1. OIDC no GitHub Actions (IDs Imutáveis)
**O que aconteceu:** A autenticação no Azure e no GCP falhava com erros de *Subject* ou *Audience mismatch*.
**A causa:** O GitHub alterou o formato do claim `sub` para repositórios novos, incluindo IDs imutáveis numéricos (ex: `repo:usuario@123/repo@456:environment:dev`). As credenciais federadas no Azure e no GCP estavam configuradas no formato antigo (apenas com os nomes).
**A solução:** Atualizei as credenciais no Azure e no GCP usando a opção "Outro emissor" (Custom Issuer), permitindo colar o formato exato com os IDs numéricos. No Azure, a correspondência agora é *case-sensitive*.

### 2. Propagação de Credenciais no Terragrunt (OCI)
**O que aconteceu:** O Terragrunt falhava ao tentar criar o bucket de state no OCI com o erro `no EC2 IMDS role found`.
**A causa:** O OCI usa uma API compatível com S3, mas o SDK da AWS (usado internamente pelo Terragrunt) não encontrava as credenciais da Oracle nos padrões esperados.
**A solução:** Mapeei as chaves do OCI (`OCI_ACCESS_KEY` e `OCI_SECRET_KEY`) para os nomes da AWS (`AWS_ACCESS_KEY_ID` e `AWS_SECRET_ACCESS_KEY`) usando `$GITHUB_ENV`. Além disso, adicionei `force_path_style = true` para evitar erros de certificado TLS (x509) no endpoint da Oracle.

### 3. O "Ovo e a Galinha" do Backend
**O que aconteceu:** O Terragrunt precisava criar o bucket de state, mas o bucket não existia.
**A causa:** O Terraform não pode criar o recurso que ele mesmo usa para guardar o state.
**A solução:** Usei a flag `--backend-bootstrap` no `init`. Como o OCI tem particularidades, adicionei um fallback (`|| terragrunt init --non-interactive`) para o caso do bucket já existir, mas a API do OCI retornar um falso erro de `NoSuchKey`. No OCI, também precisei desativar as validações de versionamento e TLS (`skip_bucket_versioning`, etc.), pois a API deles rejeita o XML no padrão AWS.

### 4. Variáveis Travando o Pipeline
**O que aconteceu:** O `terraform plan` travou pedindo o valor de `billing_account_id`.
**A causa:** A variável não tinha valor padrão e o Terraform abriu um prompt interativo.
**A solução:** Adicionei `TF_INPUT=false` globalmente e injetei o valor via `TF_VAR_billing_account_id` nos secrets do GitHub.

### 5. GCP: APIs Desativadas e Faturamento Fechado
**O que aconteceu:** O `apply` falhou com `SERVICE_DISABLED` (Compute Engine) e `accountDisabled` (Billing).
**A causa:** O GCP exige que cada API seja ativada explicitamente antes do uso, e o projeto estava sem conta de faturamento ativa.
**A solução:** Ativei as APIs via console e vinculei uma conta de faturamento válida. No código, criei o arquivo `services.tf` para gerenciar a ativação das APIs via Terraform, garantindo a automação futura.

## Reflexões Arquiteturais (O que eu aprendi de verdade)

### 1. GitHub Actions vs. GitLab CI para IaC
O GitHub Actions é excelente para CI (testes, build), mas para **CD de Infraestrutura**, ele exige muito "remendo". Tivemos que usar `actions` de terceiros para OIDC e fazer malabarismos com `$GITHUB_ENV` para passar credenciais. O GitLab CI é muito superior para esse cenário: os `child pipelines`, `id_tokens` e regras `rules:changes` são nativos e muito mais limpos.

### 2. Terragrunt vs. Terraform Cloud
O Terragrunt é uma ferramenta poderosa para monorepos gigantes, mas para um laboratório, ele adiciona uma camada de complexidade que **não se paga**. Ter que gerenciar `root.hcl`, bootstrap de backend e mapeamento de variáveis é exaustivo. O Terraform Cloud (ou os backends nativos sem Terragrunt) resolve o problema do state com muito menos atrito.

### 3. O Mercado está Certo: AWS e Azure dominam por um motivo
O GCP é maravilhoso para Kubernetes e Big Data, mas o modelo de IAM e a burocracia para habilitar APIs o tornam hostil para automação inicial. O OCI é "alienígena" e cheio de arestas (a compatibilidade S3 é parcial). A AWS e o Azure, apesar de terem seus próprios defeitos, têm um ecossistema muito mais maduro para IaC e integração com ferramentas de mercado.

## Impacto

- **Maturidade Sênior:** Aprendi a lidar com as piores arestas de cada nuvem e a documentar *por que* certas ferramentas são melhores que outras, em vez de apenas segui-las cegamente.
- **Portfólio Único:** Poucos profissionais no mercado conseguiram implementar uma pipeline completa e funcional em 4 clouds diferentes com OIDC, Terragrunt, Policy as Code e Drift Audit.
- **Decisão Técnica Embasada:** Agora sei que, para projetos futuros, se o objetivo for velocidade e simplicidade, o Terraform Cloud ou os backends nativos são a melhor escolha. O Terragrunt fica para quando o projeto crescer a ponto de exigir orquestração massiva.