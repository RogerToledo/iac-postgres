resource "aws_instance" "postgres_server" {
    ami = "ami-0c7217cdde317cfec"
    instance_type = "t3.micro"

    key_name = "AWS-Ubuntu"

    subnet_id = module.vpc.public_subnets[0]
    vpc_security_group_ids = [aws_security_group.postgres_sg.id]
    associate_public_ip_address = true

    user_data = <<-EOF
                #!/bin/bash
                set -x
                exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1
                
                echo "Aguardando estabilidade do sistema..."
                sleep 15
                
                export DEBIAN_FRONTEND=noninteractive
                
                echo "Atualizando repositorios..."
                apt-get update
                
                echo "Tentando instalar Postgres (com retry)..."
                NEXT_WAIT_TIME=0
                until apt-get install -y postgresql postgresql-contrib || [ $NEXT_WAIT_TIME -eq 5 ]; do
                    echo "Instalação falhou, tentando novamente em 5 segundos..."
                    sleep 5
                    ((NEXT_WAIT_TIME++))
                done

                if ! command -v psql &> /dev/null; then
                    echo "FATAL: Postgres não foi instalado corretamente."
                    exit 1
                fi

                echo "Configurando rede do Postgres..."
                echo "listen_addresses = '*'" >> /etc/postgresql/*/main/postgresql.conf
                
                echo "host    all             all             0.0.0.0/0               md5" >> /etc/postgresql/*/main/pg_hba.conf
                
                systemctl restart postgresql
                systemctl enable postgresql
                
                sleep 5

                echo "Definindo senha do usuario postgres..."
                sudo -u postgres psql -c "ALTER USER postgres WITH ENCRYPTED PASSWORD 'postgres';"

                echo "Instalacao finalizada com sucesso!"
                EOF

    tags = {
        Name = "Postgres-Server"
    }             
}

resource "aws_instance" "app_server" {
    ami = "ami-0c7217cdde317cfec"
    instance_type = "t3.micro"

    key_name = "AWS-Ubuntu"

    subnet_id = module.vpc.public_subnets[0]
    vpc_security_group_ids = [aws_security_group.postgres_sg.id]
    associate_public_ip_address = true

    iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

    user_data = <<-EOF
            #!/bin/bash
            apt-get update
            apt-get install -y docker.io
            usermod -aG docker ubuntu
            EOF

    tags = {
        Name = "App-Server"
    }
}