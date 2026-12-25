FROM jenkins/jenkins:lts-jdk25

USER root

# Instalar dependências básicas
RUN apt-get update && apt-get install -y curl unzip && \
    rm -rf /var/lib/apt/lists/*

# Instalar Terraform
RUN curl -fsSL https://releases.hashicorp.com/terraform/1.13.0/terraform_1.13.0_linux_amd64.zip -o tf.zip && \
    unzip tf.zip && mv terraform /usr/local/bin/ && rm tf.zip

# Instalar OpenTofu
RUN curl -fsSL https://github.com/opentofu/opentofu/releases/download/v1.13.0/tofu_1.13.0_linux_amd64.zip -o tofu.zip && \
    unzip tofu.zip && mv tofu /usr/local/bin/ && rm tofu.zip

# Instalar Terragrunt
RUN curl -fsSL https://github.com/gruntwork-io/terragrunt/releases/download/v0.68.10/terragrunt_linux_amd64 -o /usr/local/bin/terragrunt && \
    chmod +x /usr/local/bin/terragrunt

# Instalar tfsec
RUN curl -fsSL https://github.com/aquasecurity/tfsec/releases/download/v1.28.14/tfsec-linux-amd64 -o /usr/local/bin/tfsec && \
    chmod +x /usr/local/bin/tfsec

# Instalar conftest
RUN curl -fsSL https://github.com/open-policy-agent/conftest/releases/download/v0.71.1/conftest_0.71.1_Linux_x86_64.tar.gz -o conftest.tar.gz && \
    tar -xzf conftest.tar.gz && mv conftest /usr/local/bin/ && rm conftest.tar.gz

USER jenkins