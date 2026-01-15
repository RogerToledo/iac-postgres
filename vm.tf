resource "aws_key_pair" "key" {
  key_name   = "aws-key-pipeline"
  public_key = var.aws_key_pub
}

resource "aws_instance" "postgres_server" {
    ami = "ami-0c7217cdde317cfec"
    instance_type = "t3.micro"

    key_name = aws_key_pair.key.key_name

    subnet_id = module.vpc.public_subnets[0]
    vpc_security_group_ids = [aws_security_group.postgres_sg.id]
    associate_public_ip_address = false

    user_data = <<-EOF
                #!/bin/bash
                apt-get update
                apt-get install -y postgresql postgresql-contrib
                sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/g" /etc/postgresql/*/main/postgresql.conf
                echo "host    all             all             0.0.0.0/0               md5" >> /etc/postgresql/*/main/pg_hba.conf
                systemctl start postgresql
                systemctl enable postgresql

                sudo -u postgres psql -c "ALTER USER postgres WITH ENCRYPTED PASSWORD 'postgres';"

                systemctl restart postgresql
                EOF

    tags = {
        name = "Postgres-Server"
    }             
}

resource "aws_instance" "app_server" {
    ami = "ami-0c7217cdde317cfec"
    instance_type = "t3.micro"

    key_name = aws_key_pair.key.key_name

    subnet_id = module.vpc.public_subnets[0]
    vpc_security_group_ids = [aws_security_group.postgres_sg.id]
    associate_public_ip_address = true

    tags = {
        name = "App-Server"
    }
}