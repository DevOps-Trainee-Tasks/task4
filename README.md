# task4

Terraform creates a VPC, a private EC2 instance for Jenkins and Ansible, a public EC2 instance for the website, and an HTTPS Application Load Balancer. Jenkins runs Ansible to configure Nginx, Keycloak, and OAuth2 Proxy on the web instance. Visitors sign in through Keycloak before accessing the website.

## Prerequisites

- Install Terraform, AWS CLI, and the AWS CLI Session Manager plugin.
- Create the S3 bucket for Terraform state, an ACM certificate, the `task4-ansible-secrets` IAM instance profile, and the `task4/oauth2` and `task4/ansible-ssh-key` secrets.
- Set the AMI IDs and certificate ARN in `locals.tf`, and the EC2 key pair name in `terraform.tfvars`.
- Point the DNS record for `isopenkoandrii.pp.ua` to the ALB manually.

## Deploy

From the `task4` directory, run:

```bash
terraform init
terraform apply
```

The Ansible project is copied into the private EC2 AMI during the image build. After changing Ansible files, copy the updated files to `/var/lib/jenkins/ansible` on the instance or rebuild the AMI and instance.

## Access Jenkins

From the `task4` directory, open an SSM port forwarding session. Terraform supplies the current private EC2 instance ID:

```bash
aws ssm start-session \
  --region us-east-1 \
  --target "$(terraform output -raw ansible_instance_id)" \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["8080"],"localPortNumber":["8080"]}'
```

Keep the terminal open, visit `http://127.0.0.1:8080`, and run the `task4-deploy` job. Then visit `https://isopenkoandrii.pp.ua`.

## Authentication

Nginx checks the session through OAuth2 Proxy, and Keycloak handles sign-in. The current `ansible_task4/site.yml` configures GitLab as the default identity provider. To let visitors choose GitLab or GitHub, add GitHub as an identity provider, remove the automatic GitLab redirect, and run `task4-deploy`.
