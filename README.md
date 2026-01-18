# Infrastructure as Code - Postgres & Java App on AWS

Este projeto provisiona uma infraestrutura completa na AWS utilizando **Terraform**. O ambiente consiste em uma VPC customizada, um servidor de banco de dados PostgreSQL e um servidor de aplicação (Docker) preparados para comunicação segura.

![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-%23FF9900.svg?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Docker](https://img.shields.io/badge/docker-%230db7ed.svg?style=for-the-badge&logo=docker&logoColor=white)
![Postgres](https://img.shields.io/badge/postgres-%23316192.svg?style=for-the-badge&logo=postgresql&logoColor=white)

## BD Arquitetura

A infraestrutura provisionada inclui:

*   **VPC (Virtual Private Cloud)**: Rede isolada na região `us-east-1`.
*   **Subnets**: Configuração de subnets públicas.
*   **Security Groups**: Firewall stateful controlando acesso SSH (22), HTTP (8080) e Banco de Dados (5432).
*   **EC2 Postgres Server**: Instância Ubuntu com PostgreSQL instalado e configurado via script de *User Data*.
*   **EC2 App Server**: Instância Ubuntu com Docker e AWS CLI, configurada com Role IAM para puxar imagens do ECR.
*   **IAM & ECR**: Repositório de containers e permissões de acesso.

## 📋 Pré-requisitos

Antes de começar, certifique-se de ter instalado:

*   [Terraform CLI](https://developer.hashicorp.com/terraform/downloads) (v1.0+)
*   [AWS CLI](https://aws.amazon.com/cli/) configurado com suas credenciais.
*   Uma chave SSH criada na AWS ou localmente (ex: `AWS-Ubuntu.pem`).

## 🚀 Como Rodar

### 1. Clonar o Repositório

```bash
git clone https://github.com/seu-usuario/iac-postgres.git
cd iac-postgres
```

### 2. Configurar Credenciais AWS
Exporte suas credenciais no terminal (ou configure via aws configure):
```bash
export AWS_ACCESS_KEY_ID="SUA_ACCESS_KEY"
export AWS_SECRET_ACCESS_KEY="SUA_SECRET_KEY"
export AWS_REGION="us-east-1"
```

### 3. Ajustar Variáveis (Opcional)
Verifique o arquivo variables.tf (se houver) ou crie um terraform.tfvars para definir sua chave pública, caso esteja usando o recurso aws_key_pair.

### 4. Provisionar Infraestrutura
```bash
# Inicializa o Terraform e baixa os providers
terraform init

# Visualiza o plano de execução
terraform plan

# Aplica as mudanças na AWS
terraform apply --auto-approve
```

### 5. Acessar a Aplicação
Após o término, o Terraform exibirá os IPs das instâncias (se configurado nos outputs).

App Server: http://<APP_SERVER_PUBLIC_IP>:8080 (ou porta 80, dependendo do deploy).
Health Check: http://<APP_SERVER_PUBLIC_IP>:8080/health-check

### 🛠 Acesso SSH e Deploy
Preparar a Chave Privada
Para acessar as máquinas, você precisa da chave .pem correspondente à definida no Terraform. Importante: Ajuste a permissão da chave antes de usar.

```bash
chmod 400 AWS-Ubuntu.pem
```

Acessar o App Server
```bash
ssh -i AWS-Ubuntu.pem ubuntu@<IP_PUBLICO_APP_SERVER>
```

Deploy da Aplicação (Docker)
Dentro do App Server, execute o container da sua aplicação (lembre-se de apontar para o IP Privado do Postgres):

```bash
# Exemplo genérico
docker run -d \
  --name app-container \
  -p 8080:8080 \
  -e DB_HOST=<IP_PRIVADO_POSTGRES> \
  -e DB_USER=postgres \
  -e DB_PASS=postgres \
  <SUA_IMAGEM_DOCKER>
```

### 📂 Estrutura do Projeto
- main.tf: Configuração do Provider AWS e Backend (S3).
- vpc.tf: Definição de rede (VPC, Subnets, Gateway).
- vm.tf: Definição das instâncias EC2 (App e DB) e scripts de inicialização (user_data).
- security.tf: Define regras de firewall (Security Groups).
- iam.tf: Roles e Perfis de Instância para permissões AWS.
- ecr.tf: Criação do registro de imagens Docker (Elastic Container Registry).

### ⚠️ Troubleshooting Comum
1. Erro: Permission denied (publickey) no SSH

Verifique se o chmod 400 foi aplicado na chave.
Verifique se o nome da chave na AWS bate com o definido no vm.tf (key_name).
2. Erro: Connection refused na porta 5432 ou 8080

Postgres: O script de instalação pode ter falhado. Acesse a máquina e verifique o log: cat /var/log/user-data.log.
App: Verifique se o container está rodando: docker ps. Se não estiver, o Security Group bloqueia a conexão mesmo que a porta esteja aberta no firewall.
3. Erro: Network is unreachable no Postgres Server

Se a instância estiver em subnet pública mas sem IP público (associate_public_ip_address = false), ela não acessa a internet para baixar pacotes (apt-get). Atribua um IP público ou use um NAT Gateway.

### 🗑 Destruir Recursos
Para evitar cobranças na AWS, destrua a infraestrutura quando não estiver usando:
```bash
terraform destroy --auto-approve
```