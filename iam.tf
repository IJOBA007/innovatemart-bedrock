# ---------- Role 1: the EKS cluster ----------

# Trust policy: only the EKS service may use this role.
data "aws_iam_policy_document" "cluster_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["eks.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "cluster" {
  name               = "innovatemart-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.cluster_trust.json
}

# Permission: lets EKS manage the AWS resources the cluster needs.
resource "aws_iam_role_policy_attachment" "cluster" {
  role       = aws_iam_role.cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# ---------- Role 2: the servers (nodes) ----------

# Trust policy: only EC2 servers may use this role.
data "aws_iam_policy_document" "node_trust" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "node" {
  name               = "innovatemart-eks-node-role"
  assume_role_policy = data.aws_iam_policy_document.node_trust.json
}

# Permission: lets the servers join the cluster.
resource "aws_iam_role_policy_attachment" "node_worker" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

# Permission: lets the servers give each pod a network address.
resource "aws_iam_role_policy_attachment" "node_network" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

# Permission: lets the servers download app images, but not upload or delete them.
resource "aws_iam_role_policy_attachment" "node_images" {
  role       = aws_iam_role.node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}
