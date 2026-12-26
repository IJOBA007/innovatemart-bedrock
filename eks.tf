# The cluster: the Kubernetes control plane, run by AWS.
resource "aws_eks_cluster" "main" {
  name     = "innovatemart-eks"
  role_arn = aws_iam_role.cluster.arn
  version  = "1.36"

  vpc_config {
    subnet_ids = [aws_subnet.private_a.id, aws_subnet.private_b.id]

    # Servers talk to the cluster inside the network.
    endpoint_private_access = true

    # Lets you run kubectl from your own computer. You still have to sign in.
    # Production would limit this to known addresses.
    endpoint_public_access = true
  }

  # Who may enter is managed with EKS access entries.
  # Whoever creates the cluster becomes its first admin.
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Upgrade automatically instead of paying extra for an old version.
  upgrade_policy {
    support_type = "STANDARD"
  }

  # The role needs its permissions before the cluster is created.
  depends_on = [aws_iam_role_policy_attachment.cluster]
}

# The servers: EC2 machines that run the app, managed as a group by EKS.
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "innovatemart-nodes"
  node_role_arn   = aws_iam_role.node.arn
  subnet_ids      = [aws_subnet.private_a.id, aws_subnet.private_b.id]
  instance_types  = ["t3.medium"]

  # Start with 2 servers. The group may never have fewer than 1 or more than 3.
  scaling_config {
    desired_size = 2
    min_size     = 1
    max_size     = 3
  }

  # Servers need their permissions and a way out to the internet before they start.
  depends_on = [
    aws_iam_role_policy_attachment.node_worker,
    aws_iam_role_policy_attachment.node_network,
    aws_iam_role_policy_attachment.node_images,
    aws_route_table_association.private_a,
    aws_route_table_association.private_b,
  ]
}
