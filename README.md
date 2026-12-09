# terraform-basics-lab
## IaC-Infrastructure as Code

**What is IaC and its advantages ?**

!image.png

**When is “terraform init” required?**

`terraform init` initializes a Terraform working directory. It downloads providers, installs modules and configures the backend.

You should run it in these situations:

| Situation | Run `terraform init`? |
| --- | --- |
| First time using a Terraform project | Yes |
| New provider added or provider version changed | Yes |
| New module added | Yes |
| Backend configuration changed (S3, Azure Storage, etc.) | Yes |
| Switching or migrating backend | Yes, often with `-migrate-state` |
| Cloning a Terraform project from Git | Yes |
| Changing `.tf` resource configuration only | No |
| Changing variable values in `.tfvars` | No |
| Running `terraform plan` repeatedly | No |

### **Terraform State: Local vs Remote Backend**

| Feature | Local State | Remote Backend |
| --- | --- | --- |
| Storage | Local machine (`terraform.tfstate`) | Remote storage (S3, Azure Blob, HCP Terraform) |
| Collaboration | Difficult; mainly individual use | Multiple team members |
| Security | Less secure; local file exposure risk | Better access control and encryption |
| State Locking | No built-in locking for local state | Supports state locking (backend-dependent) |
| Backup | Manual backup | Centralized backup/versioning (backend-dependent) |
| Team usage | Small projects / learning | Team and production environments |

**Advantages of Remote Backend:**

1. **Collaboration:** Team members share the same state.
2. **Security:** Centralized storage, encryption and access control.
3. **State Locking:** Prevents simultaneous Terraform operations from modifying the state.
4. **Backup:** Versioning and recovery options.
5. **Consistency:** Everyone works with the latest shared state.

**Example – AWS S3 Backend:**

```
terraform {
  backend "s3" {
    bucket       = "my-terraform-state"
    key          = "dev/terraform.tfstate"
    region       = "eu-central-1"
    use_lockfile = true
  }
}
```

**Remember:**

- Local state → Simple, individual use.
- Remote state → Collaboration, security and centralized management.
- State locking → Prevents concurrent state modifications.

**What are important Terraform meta-arguments?**

| Meta-argument | Purpose |
| --- | --- |
| `count` | Create multiple instances using a numeric count |
| `for_each` | Create multiple instances using a map or set |
| `depends_on` | Define explicit resource dependencies |
| `provider` | Select a specific provider configuration |
| `lifecycle` | Control resource lifecycle behaviour |

**Examples**

**1. count – Create multiple EC2 instances**

```
resource "aws_instance" "web" {
  count         = 3
  ami           = "ami-12345678"
  instance_type = "t3.micro"
}
```

Creates three EC2 instances.

**2. for_each – Create instances using a map**

```
resource "aws_instance" "web" {
  for_each = {
    dev  = "t3.micro"
    prod = "t3.medium"
  }

  ami           = "ami-12345678"
  instance_type = each.value

  tags = {
    Name = each.key
  }
}
```

Creates two EC2 instances with different configurations.

**3. depends_on – Explicit dependency**

```
resource "aws_instance" "web" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  depends_on = [
    aws_security_group.web_sg
  ]
}
```

Terraform creates the security group before the EC2 instance.

**4. provider – Select provider**

```
resource "aws_instance" "web" {
  provider      = aws.eu
  ami           = "ami-12345678"
  instance_type = "t3.micro"
}
```

Uses the AWS provider configuration aliased as `eu`.

**5. lifecycle – Control resource behaviour**

```
resource "aws_instance" "web" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  lifecycle {
    create_before_destroy = true
    prevent_destroy       = true
    ignore_changes        = [tags]
  }
}
```

Controls how Terraform creates, updates and destroys resources.

**Interview questions**

| Question | Short answer |
| --- | --- |
| `count` vs `for_each`? | Count uses numeric indexes; for_each uses keys. |
| What is `depends_on`? | Explicitly defines dependencies. |
| What is `prevent_destroy`? | Prevents Terraform from destroying a resource. |
| What is `ignore_changes`? | Ignores changes to specified attributes during planning. |
| What is `create_before_destroy`? | Creates replacement before destroying the old resource. |
|  |  |

**Remember:** Meta-arguments control *how Terraform manages resources*, whereas normal arguments such as `ami`, `instance_type` and `subnet_id` define *what infrastructure Terraform creates*.

**What is Infrastructure Drift?**

**Infrastructure drift** occurs when the actual infrastructure (AWS/Azure) differs from the Terraform configuration (`.tf` files), for example, when someone manually changes an EC2 instance in the AWS Console.

**How to detect and fix it:**

1. **Detect drift**
    
    ```
    terraform plan
    
    **Step 2**.: To keep the changes and update the state to match the actual infrastructure.
    **Step 3**.: To discard the changes and to update infrastructure to match the desired state. 
    ```
    
2. **Update Terraform state to match actual infrastructure** (without changing the infrastructure):
    
    ```
    Update the configuration files(.tf) to match the actual infrastructure and then run the below commands:
    terraform plan -refresh-only
    terraform apply -refresh-only
    ```
    
3. **Reconcile infrastructure with Terraform configuration** (restore the desired configuration):
    
    ```
    terraform plan
    terraform apply
    ```
    

**Important distinction:**

- `apply -refresh-only`: Updates Terraform state to reflect the actual infrastructure.
- Normal `apply`: Changes infrastructure to match the `.tf` configuration.

**Best practice:** Avoid manual infrastructure changes in the cloud console. Make changes through Terraform to prevent drift.

**What is Import in Terraform?**

**Terraform Import** allows you to bring an existing infrastructure resource (created manually or by another tool) under Terraform management.

For example, you created an EC2 instance manually in the AWS Console. You can import it into Terraform so that Terraform can manage it using configuration files and state.

**Important:** Import does not create a new resource or automatically generate the Terraform configuration when using the traditional CLI command. It connects the existing resource to Terraform state.

**Step 1: Create a resource block**

In `main.tf`:

```
resource "aws_instance" "my_server" {
  # Add the required configuration
}
```

**Step 2: Import the existing EC2 instance**

```
terraform init

terraform import aws_instance.my_server i-0123456789abcdef0
```

- `aws_instance.my_server` = Terraform resource address.
- `i-0123456789abcdef0` = Existing AWS EC2 instance ID.

**Step 3: Check the Terraform state**

```
terraform state list
```

To inspect the imported resource:

```
terraform state show aws_instance.my_server
```

**Step 4: Complete your Terraform configuration**

Use the resource attributes to write the matching configuration in `main.tf`, for example:

```
resource "aws_instance" "my_server" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"

  tags = {
    Name = "my-server"
  }
}
```

**Step 5: Check for differences**

```
terraform plan
```

Review the plan and update your configuration until Terraform shows:

```
No changes. Your infrastructure matches the configuration.
```

**Important Terraform state commands**

| Command | Purpose |
| --- | --- |
| `terraform state list` | List resources in state |
| `terraform state show <resource>` | Show resource details |
| `terraform state mv <source> <destination>` | Rename/move resource address in state |
| `terraform state rm <resource>` | Remove resource from state, not from AWS |
| `terraform state pull` | Download current state |
| `terraform state push` | Upload a state file |

**Modern alternative 1: Configuration-driven import**

Terraform 1.5+ also supports import blocks:

```
import {
  to = aws_instance.my_server
  id = "i-0123456789abcdef0"
}

resource "aws_instance" "my_server" {
}
```

Then run:

```
terraform plan -generate-config-out=generated.tf
terraform apply
```

Terraform can generate configuration for the imported resource.

**Modern alternative 2: Terraformer Tool**

**Terraformer** is an open-source tool that imports existing cloud infrastructure into Terraform. It automatically generates:

- Terraform configuration files (`.tf`)
- Terraform state files (`.tfstate`)

**Example: Import AWS EC2**

**Install on Linux (Ubuntu)**

```
sudo apt-get update
sudo apt-get install -y wget unzip
```

Download the Linux binary from the Terraformer GitHub releases, then install it:

```
sudo install terraformer-linux-amd64 /usr/local/bin/terraformer
terraformer version
```

**Configure AWS credentials**

```
aws configure
```

**Import AWS EC2 instances**

```
terraformer import aws \
  --resources=ec2_instance \
  --regions=eu-central-1
```

**Review generated files**

Terraformer generates `.tf` and `.tfstate` files under the `generated/` directory.

**Validate**

```
terraform init
terraform plan
```

**Note:** The original Terraformer repository was archived in March 2026. For new projects, prefer Terraform-native `import` blocks with `-generate-config-out`.

### **Terraform Import vs Terraformer**

| Terraform Import | Terraformer |
| --- | --- |
| Imports individual resources | Imports multiple resources |
| Does not generate `.tf` configuration with traditional CLI import | Generates `.tf` configuration |
| Terraform-native | External tool |

**Note:** The original Terraformer repository was archived in March 2026 and is no longer maintained. For new projects, prefer Terraform's native `import` blocks with `-generate-config-out`.

**Interview-ready answer**

"Terraform Import is used to bring existing infrastructure under Terraform management. First, I define a resource block, then import the existing resource using `terraform import`. I verify it using `terraform state show`, complete the Terraform configuration, and run `terraform plan` to ensure that the configuration matches the actual infrastructure."

Key point

**Import = Existing infrastructure → Terraform state → Terraform configuration → Terraform management.**

Importing does not automatically mean Terraform owns or changes the infrastructure immediately; the configuration and subsequent plan determine what Terraform will manage.

### **Terraform Blocks**

Terraform uses different blocks to define infrastructure, configure providers and manage values.

**Provider Block**

Specifies which cloud provider Terraform should use.

```
provider "aws" {
  region = "eu-central-1"
}
```

**Resource Block**

Creates and manages infrastructure resources.

```
resource "aws_instance" "web" {
  ami           = "ami-12345678"
  instance_type = "t3.micro"
}
```

**Local Block**

Defines local values that can be reused within the configuration.

```
locals {
  environment = "dev"
  instance_type = "t3.micro"
}

resource "aws_instance" "web" {
  ami           = "ami-12345678"
  instance_type = local.instance_type

  tags = {
    Environment = local.environment
  }
}
```

**Data Block**

Reads information about existing infrastructure without creating it.

```
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}
```

Use it in a resource:

```
ami = data.aws_ami.ubuntu.id
```

**Output Block**

Displays important information after Terraform deployment.

```
output "instance_public_ip" {
  value = aws_instance.web.public_ip
}
```

Run:

```
terraform output
```

**Dynamic Block**

Creates repeated nested configuration blocks dynamically, based on a list or map.

```
variable "ingress_rules" {
  default = [
    { port = 80, protocol = "tcp" },
    { port = 443, protocol = "tcp" }
  ]
}

resource "aws_security_group" "web" {
  name = "web-sg"

  dynamic "ingress" {
    for_each = var.ingress_rules
    content {
      from_port   = ingress.value.port
      to_port     = ingress.value.port
      protocol    = ingress.value.protocol
      cidr_blocks = ["10.0.0.0/16"]
    }
  }
}
```

**Quick Summary**

| Block | Purpose |
| --- | --- |
| `provider` | Configures cloud provider |
| `resource` | Creates/manages infrastructure |
| `locals` | Defines reusable local values |
| `data` | Reads existing infrastructure |
| `output` | Displays resource information |
| `dynamic` | Generates repeated nested blocks |

**Interview tip:** Resource creates infrastructure, Data reads existing infrastructure, Locals reuse values, Output displays values, and Dynamic generates repeated nested blocks.

### **Terraform Provisioners**

Provisioners execute commands or copy files during resource creation or destruction.

**local-exec**

Executes a command on the machine running Terraform.

```
provisioner "local-exec" {
  command = "echo EC2 instance created"
}
```

**remote-exec**

Executes commands directly on a remote server using SSH or WinRM.

```
provisioner "remote-exec" {
  inline = [
    "sudo apt update",
    "sudo apt install -y nginx"
  ]
}
```

**file**

Copies files from the local machine to a remote server (or vice versa).

```
provisioner "file" {
  source      = "app.conf"
  destination = "/tmp/app.conf"
}
```

**Quick Summary**

| Provisioner | Purpose | Execution |
| --- | --- | --- |
| `local-exec` | Execute commands | Local machine |
| `remote-exec` | Execute commands | Remote server |
| `file` | Copy files | Between local and remote |

**Interview tip:** Prefer cloud-init/User Data or configuration management tools like Ansible over provisioners whenever possible.

**What is Terraform null_resource?**

A `null_resource` does not create actual infrastructure. It is used to execute commands or provisioners based on triggers.

**Example:**

```
resource "null_resource" "setup" {
  triggers = {
    instance_id = aws_instance.web.id
  }

  provisioner "local-exec" {
    command = "echo EC2 instance created"
  }
}
```

**Key points:**

- No physical infrastructure is created.
- `local-exec`, `remote-exec` and `file` provisioners can be used.
- `triggers` cause replacement when their values change.
- Modern alternative: `terraform_data`.

Modules

Environments

**What is OpenTofu?**

**OpenTofu** is an open-source Infrastructure as Code (IaC) tool and a community-driven fork of Terraform. It uses HCL to provision and manage infrastructure across AWS, Azure, GCP, Kubernetes, etc. 

Official guide : OpenTofu Linux installation.

**How to use it:**

Same workflow as Terraform, but replace `terraform` with `tofu`.

```
tofu init       # Initialize
tofu fmt        # Format code
tofu validate   # Validate configuration
tofu plan       # Preview changes
tofu apply      # Deploy infrastructure
tofu destroy    # Delete infrastructure
```

**Example:**

```
resource "aws_instance" "web" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"
}
```

**Key difference:** Terraform uses `terraform`; OpenTofu uses `tofu`. OpenTofu is licensed under MPL 2.0.

### **Terraform Module**

A **Module** is a reusable collection of Terraform configuration files (`.tf`) used to group and manage related infrastructure resources.

**It helps avoid code duplication and makes infrastructure easier to maintain.**

**Example:**

Project structure:

```
project/
├── main.tf
└── modules/
    └── ec2/
        └── main.tf
```

**modules/ec2/main.tf**

```
resource "aws_instance" "web" {
  ami           = "ami-xxxxxxxx"
  instance_type = "t2.micro"
}
```

**main.tf (Parent Module)**

```
module "web_server" {
  source = "./modules/ec2"
}
```

**Key points:**

- Parent Module: Main configuration.
- Child Module: Reusable module called by the parent module.
- Source: Specifies the module location (local path, Git or Terraform Registry).

**Command:** `terraform init` downloads and initializes required modules.

### **Terraform Workspace**

A **Terraform Workspace** allows you to manage multiple independent state files using the same Terraform configuration.

It is useful for managing separate environments such as DEV, TEST and PROD without duplicating code.

**Example:**

```
# Create workspaces
terraform workspace new dev
terraform workspace new test
terraform workspace new prod

# List workspaces
terraform workspace list

# Switch workspace
terraform workspace select dev

# Show current workspace
terraform workspace show

# Delete workspace
terraform workspace delete test
```

**Key points:**

- Same Terraform configuration.
- Separate state files for each workspace.
- Infrastructure is managed independently.
- Useful for DEV, TEST and PROD environments.

**Remember:** Workspaces separate Terraform state, not the actual cloud accounts, credentials or infrastructure permissions.

### **VARIABLE PRECEDENCE-Important for Interview** 🙂

Defines the priority level for variables in Terraform. Terraform will pick the variables in the following order:

1. CLI - **Highest Priority**
2. `auto.tfvars`
3. `terraform.tfvars.json`
4. `terraform.tfvars`
5. Environment Variables
6. `variable.tf` (default values) - **Lowest Priority**
