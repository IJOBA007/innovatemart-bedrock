# InnovateMart: Project Bedrock

Terraform code for running a retail microservices application on Amazon EKS, in `eu-west-1` (Ireland).

I first built this in October 2025 as my final project for AltSchool Cloud Engineering. The Terraform files were empty when I uploaded them here, so I have since rebuilt the core parts, with AI help.

## Status

| Part | File | State |
| --- | --- | --- |
| Network: VPC, public and private subnets in two zones | `vpc.tf` | Written |
| Internet gateway, NAT gateway and routes | `routes.tf` | Written |
| IAM roles for the cluster and its servers | `iam.tf` | Written |
| EKS cluster and managed node group | `eks.tf` | Written |
| Read-only developer access | `dev_access.tf` | Not rebuilt |
| Retail application and load balancer | `*.yaml` | Not rebuilt |
| GitHub Actions pipeline | `terraform.yml` | Not rebuilt |

The written parts pass `terraform validate`. This rebuilt version has not been deployed to AWS.

## Design choices

- **Servers in private subnets.** They have no public addresses. In a full setup, visitors reach them through a load balancer.
- **Two availability zones.** EKS requires at least two, and one can fail without taking down both servers.
- **One NAT gateway.** This keeps the cost down. Production would use one in each zone.
- **Separate IAM roles.** The cluster and the servers each get only the AWS policies they need. These are AWS managed policies, which are broader than custom ones.
- **EKS access entries.** These control who can enter the cluster, instead of the older `aws-auth` ConfigMap.

## Check the code

You need Terraform 1.10 or later. These commands do not need an AWS account and create nothing.

```bash
terraform init
terraform validate
```

Running `terraform apply` creates resources that charge by the hour, including the EKS cluster, servers and NAT gateway. Run `terraform destroy` when you finish.
