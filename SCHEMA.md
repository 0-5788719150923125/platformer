# Platformer Module Schema

Auto-generated from variables.tf and outputs.tf files. Do not edit manually.

This document shows the YAML structure for fragments in `fragments/` directory.

## Supported Modules

- [access](#module-access)
- [applications](#module-applications)
- [arcbot](#module-arcbot)
- [archivist](#module-archivist)
- [build](#module-build)
- [clairevoyance](#module-clairevoyance)
- [compute](#module-compute)
- [config](#module-config)
- [configuration-management](#module-configuration-management)
- [domains](#module-domains)
- [hashing](#module-hashing)
- [iopacs](#module-iopacs)
- [iorchestrator](#module-iorchestrator)
- [ioshare](#module-ioshare)
- [legacy](#module-legacy)
- [networking](#module-networking)
- [observability](#module-observability)
- [portal](#module-portal)
- [preflight](#module-preflight)
- [resolver](#module-resolver)
- [root](#module-root)
- [secrets](#module-secrets)
- [storage](#module-storage)
- [tenants](#module-tenants)
- [tests](#module-tests)
- [workspaces](#module-workspaces)


## Module: access

Path: [`./access`](./access)

Centralized access control reporting using dependency inversion. Modules declare the IAM roles, security groups, and resource policies they provision, and the audit module aggregates them into a single JSON report rendered in AWS-native format.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation and artifact naming | [./access/variables.tf:5](./access/variables.tf#L5) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for constructing IAM role ARNs in trust policies | [./access/variables.tf:10](./access/variables.tf#L10) |
| `aws_region` | `string` | No | AWS region for S3 upload commands and console URLs | [./access/variables.tf:15](./access/variables.tf#L15) |
| `access_requests` | `list(object)` | No | IAM access requests from modules (dependency inversion - access creates IAM resources) | [./access/variables.tf:22](./access/variables.tf#L22) |
| `iam_roles` | `list(object)` | No | IAM role descriptions from modules not yet migrated to access_requests (report-only) | [./access/variables.tf:56](./access/variables.tf#L56) |
| `security_groups` | `list(object)` | No | Security group declarations from all modules with rules | [./access/variables.tf:69](./access/variables.tf#L69) |
| `resource_policies` | `list(object)` | No | Resource-level policies (S3 bucket policies, SQS queue policies) | [./access/variables.tf:95](./access/variables.tf#L95) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `iam_role_arns` | IAM role ARNs keyed by module-purpose (return path to consuming modules) | [./access/outputs.tf:5](./access/outputs.tf#L5) |
| `iam_role_names` | IAM role names keyed by module-purpose (return path to consuming modules) | [./access/outputs.tf:10](./access/outputs.tf#L10) |
| `instance_profile_names` | Instance profile names keyed by module-purpose (return path to consuming modules) | [./access/outputs.tf:15](./access/outputs.tf#L15) |
| `instance_profile_arns` | Instance profile ARNs keyed by module-purpose (return path to consuming modules) | [./access/outputs.tf:20](./access/outputs.tf#L20) |
| `bucket_requests` | S3 bucket request for access report storage (dependency inversion to storage module) | [./access/outputs.tf:25](./access/outputs.tf#L25) |
| `report_ready` | Opaque dependency handle - changes whenever the access report is rewritten. Pass to null_resource triggers to guarantee the file exists before use. | [./access/outputs.tf:30](./access/outputs.tf#L30) |
| `artifact_requests` | Artifact registry entry for the access control report (dependency inversion to portal) | [./access/outputs.tf:35](./access/outputs.tf#L35) |
| `report_path` | Local filesystem path to the generated JSON access report | [./access/outputs.tf:40](./access/outputs.tf#L40) |
| `access_summary` | Summary of access control policies by module | [./access/outputs.tf:45](./access/outputs.tf#L45) |

## Module: applications

Path: [`./applications`](./applications)

Data transformation layer for application deployment. Enriches application requests with file paths and routes them to appropriate deployment modules.

### Fragment Structure

```yaml
services:
  applications:
    <key>:
      type: string  # "ssm", "compose", "user-data", "helm", or "ansible"
      script: string  # Script filename in applications/scripts/ directory
      params: {}  # map(string) - Environment variables for script execution
      environment: {}  # map(string)
      repository: string  # Source repository: git URL (compose) or Helm repository URL (helm)
      ref: string  # Branch, tag or commit (default: the remote's default branch)
      path: string  # Compose project directory inside the repository (default: .)
      directory: string  # Checkout location (default: /opt/stacks/<name>)
      profiles: []  # list(string) - Compose profiles to run (becomes COMPOSE_PROFILES)
      ports: []  # list(string) - Host firewall openings, e.g. "443/tcp", "51000-51999/udp"
      command: string
      stop_command: string  # Run when the unit stops, e.g. "./launch stop" (default: none)
      secrets: {}  # map(string)
      playbook: string  # Playbook directory name in applications/ansible/ or <module>/ansible/
      playbook_file: string  # Playbook filename within playbook directory (default: playbook.yml)
      chart: string  # Chart name (e.g., "ingress-nginx") (default: ingress-nginx)
      version: string  # Chart version
      namespace: string  # Kubernetes namespace (auto-created if doesn't exist)
      release_name: string  # Helm release name (defaults to chart name)
      values: string  # Inline YAML values for Helm chart
      wait: bool  # Wait for Helm resources to be ready (default: true)
      timeout: number  # Timeout in seconds for Helm operations (default: 300)
      targeting:  # object
        mode: string  # "wildcard" | "tags" - wildcard targets ALL SSM instances (default: wildcard)
        tags: {}  # map - Tag-based targeting: {Class = ["web", "db"]} (default: db)
      hosts:  # map
        <key>:
          instance_id: string  # Instance to deploy to
          environment: {}  # map(string) - Replaces the app's values for this host
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `application_requests` | `list(object)` | No | Application installation requests from compute module (dependency inversion) | [./applications/variables.tf:1](./applications/variables.tf#L1) |
| `config` | `map(object)` | No | Standalone application definitions from services.applications (not tied to compute classes) | [./applications/variables.tf:51](./applications/variables.tf#L51) |
| `secret_arns` | `map` | No | Secrets that applications may name in `secrets`: key under services.secrets -> ARN | [./applications/variables.tf:178](./applications/variables.tf#L178) |
| `aws_region` | `string` | No | Region of the secrets (hosts read them at deploy time) | [./applications/variables.tf:184](./applications/variables.tf#L184) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `requests` | All enriched application requests - consumer modules filter by type field | [./applications/outputs.tf:3](./applications/outputs.tf#L3) |

## Module: arcbot

Path: [`./arcbot`](./arcbot)

Multi-target AI bot module. Routes config by target type:

### Fragment Structure

```yaml
services:
  arcbot:
    <key>:
      target: string  # "atlassian" or "discord"
      ai_backend: string  # default: bedrock
      debug: bool  # default: false
      system_prompt: string
      response_rate: number  # default: 0
      bedrock_model_id: string  # default: us.anthropic.claude-haiku-5-5
      bedrock_max_tokens: number  # default: 4096
      bedrock_temperature: number
      deny_list: []  # list(string)
      image_model_id: string  # default: stability.stable-image-core-v1:1
      image_model_region: string  # default: us-west-2
      atlassian_base_url: string
      atlassian_email: string
      project_keys: []  # list(string)
      queue_visibility_timeout: number  # default: 300
      lambda_timeout: number  # default: 300
      lambda_memory: number  # default: 512
      devin_poll_interval: number  # default: 15
      devin_max_wait: number  # default: 720
      discord_nickname: string
      discord_history_limit: number  # default: 20
      discord_tool_channels: []  # list(string)
      knowledge_base_enabled: bool  # default: false
      embedding_model_id: string  # default: amazon.titan-embed-text-v2:0
      kb_max_results: number  # default: 5
      kb_chunking_strategy: string  # default: SEMANTIC
      kb_document_paths: []  # list(string)
      kb_supported_extensions: []  # list(string)
      kb_exclude_patterns: []  # list(string)
      kb_sync_interval: number  # default: 0
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Unique deployment identifier for resource naming and tagging | [./arcbot/variables.tf:1](./arcbot/variables.tf#L1) |
| `config` | `map(object)` | No | Map of bot configurations keyed by bot name, with target type discriminator | [./arcbot/variables.tf:6](./arcbot/variables.tf#L6) |
| `atlassian_secret_arn` | `string` | **Yes** | ARN of the replicated Atlassian PAT in Secrets Manager (from secrets module) | [./arcbot/variables.tf:94](./arcbot/variables.tf#L94) |
| `devin_secret_arn` | `string` | **Yes** | ARN of the replicated Devin API key in Secrets Manager (from secrets module) | [./arcbot/variables.tf:99](./arcbot/variables.tf#L99) |
| `aws_profile` | `string` | No | AWS CLI profile name for provisioner scripts (KB index creation, ingestion jobs) | [./arcbot/variables.tf:104](./arcbot/variables.tf#L104) |
| `kb_documents_bucket_trigger` | `string` | No | Replacement sentinel from storage module - changes when the KB documents bucket is recreated | [./arcbot/variables.tf:110](./arcbot/variables.tf#L110) |
| `kb_documents_bucket_name` | `string` | No | KB documents S3 bucket name from storage module (dependency inversion) | [./arcbot/variables.tf:116](./arcbot/variables.tf#L116) |
| `kb_documents_bucket_arn` | `string` | No | KB documents S3 bucket ARN from storage module (dependency inversion) | [./arcbot/variables.tf:122](./arcbot/variables.tf#L122) |
| `event_bus_webhooks` | `map` | No | Event bus webhook URLs from portal module | [./arcbot/variables.tf:128](./arcbot/variables.tf#L128) |
| `access_iam_role_arns` | `map` | No | IAM role ARNs from access module (keyed by module-purpose) | [./arcbot/variables.tf:135](./arcbot/variables.tf#L135) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./arcbot/variables.tf:141](./arcbot/variables.tf#L141) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `webhook_urls` | HTTPS endpoints receiving Atlassian webhook events (keyed by bot name) | [./arcbot/outputs.tf:1](./arcbot/outputs.tf#L1) |
| `queue_urls` | SQS queue URLs receiving Atlassian events (keyed by bot name) | [./arcbot/outputs.tf:6](./arcbot/outputs.tf#L6) |
| `dlq_urls` | Dead letter queue URLs for failed event processing (keyed by bot name) | [./arcbot/outputs.tf:11](./arcbot/outputs.tf#L11) |
| `lambda_function_names` | Lambda function names for log tailing and manual invocation (keyed by bot name) | [./arcbot/outputs.tf:16](./arcbot/outputs.tf#L16) |
| `knowledge_base_id` | Bedrock Knowledge Base ID (null when KB is disabled) | [./arcbot/outputs.tf:21](./arcbot/outputs.tf#L21) |
| `bucket_requests` | Bedrock Knowledge Base document store for arcbot RAG | [./arcbot/outputs.tf:26](./arcbot/outputs.tf#L26) |
| `kb_documents_bucket` | S3 bucket name for KB documents (null when KB is disabled) | [./arcbot/outputs.tf:39](./arcbot/outputs.tf#L39) |
| `event_bus_requests` | KB ingestion lifecycle events (arcbot) | [./arcbot/outputs.tf:44](./arcbot/outputs.tf#L44) |
| `commands` | Trigger KB document re-indexing for arcbot RAG | [./arcbot/outputs.tf:56](./arcbot/outputs.tf#L56) |
| `access_requests` | IAM access requests for the access module (access creates resources, returns ARNs) | [./arcbot/outputs.tf:80](./arcbot/outputs.tf#L80) |
| `access_resource_policies` | Resource-level policies for the access module (SQS queue policy) | [./arcbot/outputs.tf:86](./arcbot/outputs.tf#L86) |
| `service_url_entries` | Structured service URL entries for the portal service registry | [./arcbot/outputs.tf:91](./arcbot/outputs.tf#L91) |
| `discord_bots` | Discord bot container info (keyed by bot name) | [./arcbot/outputs.tf:112](./arcbot/outputs.tf#L112) |

## Module: archivist

Path: [`./archivist`](./archivist)

Produces a scrubbed, versioned tarball of the `platformer/` codebase on every `terraform apply`. The archive is safe to distribute - sensitive strings (AWS account IDs, internal domain names, S3 bucket names, and account-specific targets) are replaced with generic placeholders before packaging.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `bucket_name` | `string` | No | S3 bucket name for archive uploads. Empty string disables upload. | [./archivist/variables.tf:1](./archivist/variables.tf#L1) |
| `aws_profile` | `string` | No | AWS CLI profile used for the s3 cp upload command. | [./archivist/variables.tf:7](./archivist/variables.tf#L7) |
| `aws_region` | `string` | No | AWS region where the upload bucket lives. Used to build the S3 console URL. | [./archivist/variables.tf:13](./archivist/variables.tf#L13) |
| `repo_name` | `string` | No | CodeCommit repository name for git-based archive storage. Empty string disables git commits. | [./archivist/variables.tf:19](./archivist/variables.tf#L19) |
| `fragments` | `list` | No | Resolved fragment names. Only these are included in the archive; all others are removed from fragments/. | [./archivist/variables.tf:25](./archivist/variables.tf#L25) |
| `fragment_files` | `map` | No |  | [./archivist/variables.tf:31](./archivist/variables.tf#L31) |
| `report_path` | `string` | No | Filesystem path to the access report JSON. Empty string disables upload. | [./archivist/variables.tf:42](./archivist/variables.tf#L42) |
| `report_ready` | `string` | No | Opaque dependency handle from access module - changes when the report is rewritten. | [./archivist/variables.tf:48](./archivist/variables.tf#L48) |
| `report_bucket_name` | `string` | No | S3 bucket name for the access report. Empty string disables upload. | [./archivist/variables.tf:54](./archivist/variables.tf#L54) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `bucket_requests` | Versioned platformer source archives produced by the archivist module | [./archivist/outputs.tf:1](./archivist/outputs.tf#L1) |
| `repository_requests` | Git-based archive of scrubbed platformer codebase for GitOps workflows | [./archivist/outputs.tf:20](./archivist/outputs.tf#L20) |
| `artifact_requests` | Artifact registry entries for the portal module (dependency inversion). Each entry describes a build artifact produced by this module. | [./archivist/outputs.tf:35](./archivist/outputs.tf#L35) |
| `archive_path` | Absolute path of the most-recently-built archive on the local filesystem. | [./archivist/outputs.tf:40](./archivist/outputs.tf#L40) |

## Module: build

Path: [`./build`](./build)

Golden AMI builds for EC2 classes using Packer with SSM communicator. Extracted from compute to sit earlier in the dependency graph, enabling direct S3 access during builds.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./build/variables.tf:2](./build/variables.tf#L2) |
| `aws_profile` | `string` | No | AWS CLI profile for Packer and S3 operations | [./build/variables.tf:7](./build/variables.tf#L7) |
| `config` | `any` | No | Compute service configuration - map of class name to class definition (filtered to build: true internally) | [./build/variables.tf:13](./build/variables.tf#L13) |
| `standalone_applications` | `any` | No | Standalone application definitions (services.applications) for golden AMI inclusion | [./build/variables.tf:19](./build/variables.tf#L19) |
| `vpc_id` | `string` | **Yes** | VPC ID for Packer build instances (default network) | [./build/variables.tf:25](./build/variables.tf#L25) |
| `subnet_id` | `string` | **Yes** | Subnet ID for Packer build instances (default network public subnet) | [./build/variables.tf:30](./build/variables.tf#L30) |
| `application_scripts_bucket` | `string` | No | S3 bucket name for application scripts/playbooks (from storage module) | [./build/variables.tf:35](./build/variables.tf#L35) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./build/variables.tf:42](./build/variables.tf#L42) |
| `access_instance_profile_names` | `map` | No | Instance profile names from access module (keyed by module-purpose) | [./build/variables.tf:48](./build/variables.tf#L48) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `built_amis` | Map of class name to golden AMI ID built by Packer | [./build/outputs.tf:5](./build/outputs.tf#L5) |
| `artifact_requests` | Artifact registry entries for built golden AMIs (dependency inversion to portal). | [./build/outputs.tf:10](./build/outputs.tf#L10) |
| `access_requests` | IAM access requests for the access module (access creates resources, returns ARNs) | [./build/outputs.tf:15](./build/outputs.tf#L15) |
| `commands` | Packer build commands for CLI display and portal actions | [./build/outputs.tf:20](./build/outputs.tf#L20) |

## Module: clairevoyance

Path: [`./clairevoyance`](./clairevoyance)

Medical AI inference platform on AWS SageMaker.

### Fragment Structure

```yaml
services:
  clairevoyance:
    studio_instance_type: string  # default: ml.t3.medium
    notebook_instance_type: string  # NVIDIA A10G, 24GB VRAM (default: ml.g5.2xlarge)
    notebook_volume_size: number  # GB for Docker storage (default: 512)
    inference_instance_type: string  # default: ml.g5.2xlarge
    inference_models:  # list
      - model_name: string  # medgemma, chexagent, medsam2, classifier
        instance_type: string  # Override global inference_instance_type
        instance_count: number  # Number of instances for this model (default: 1)
    ecr_repositories: []  # list(string)
    domain_name: string  # default: *.dev-platform.example.com
    route53_zone_name: string  # default: dev-platform.example.com
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./clairevoyance/variables.tf:2](./clairevoyance/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./clairevoyance/variables.tf:7](./clairevoyance/variables.tf#L7) |
| `aws_region` | `string` | **Yes** | AWS region for deployment | [./clairevoyance/variables.tf:17](./clairevoyance/variables.tf#L17) |
| `aws_profile` | `string` | **Yes** | AWS CLI profile name for authentication | [./clairevoyance/variables.tf:22](./clairevoyance/variables.tf#L22) |
| `config` | `object` | No | ClaireVoyance medical AI platform configuration | [./clairevoyance/variables.tf:29](./clairevoyance/variables.tf#L29) |

## Module: compute

Path: [`./compute`](./compute)

Unified compute provisioning with type-based routing. Single configuration interface for EC2, EKS, and future compute platforms.

### Fragment Structure

```yaml
services:
  compute:
    <key>:
      type: string  # REQUIRED: "ec2", "eks", "ecs", "localhost", or "instance" - determines compute implementation
      cloud: string  # Cloud adapter, e.g. "oci"
      adopt: []  # list(string) - Existing instance IDs to adopt (import) instead of creating, by index. Single-tenant classes only.
      oci:  # object
        shape: string  # e.g. "VM.Standard.E2.1.Micro"
        ocpus: number  # Flex shapes only
        memory_in_gbs: number  # Flex shapes only
        image_id: string  # Image OCID used at launch
        subnet_id: string  # Existing subnet OCID (referenced, never managed by compute)
        availability_domain: string  # e.g. "pdyy:US-ASHBURN-AD-1"
        compartment_id: string  # Defaults to the subnet's compartment
        assign_public_ip: bool  # Ephemeral public IP on the primary VNIC (default: true)
        ssh_authorized_keys: string  # Public key(s) installed at launch
        boot_volume_size_in_gbs: number  # Default: the image's size
        ingress:  # list - Inbound rules: one network security group per class,
          - protocol: string  # attached to its instances only ("tcp" or "udp")
            ports: string  # "443" or a range, "51000-51999"
            source: string  # CIDR (default: 0.0.0.0/0)
            description: string
      aws:  # object
        ami_ssm_parameter: string
        ami_filter: string
        ami_owner: string
        instance_type: string
        volume_size: number
        volume_type: string
        user_data_script: string
        subnet_tier: string
        associate_public_ip: bool
        security_group_ids: []  # list(string)
        ingress:  # list
          - port: number
            cidrs: []  # list(string)
            protocol: string  # default: http
        build: bool
        swap_size: number
        zram_size: number
        mode: string
        cluster_port: number
        volumes:  # list
          - name: string
            size: number
            mount_path: string
            type: string  # default: gp3
            iops: number
            throughput: number
            fs_type: string  # default: ext4
            device: string
      network_name: string  # Name of network to use (from networks map). If null, uses default VPC.
      ami_ssm_parameter: string  # SSM parameter path for AMI ID (e.g., "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64") - deterministic, AWS-maintained
      ami_filter: string  # AWS AMI name filter (e.g., "Windows_Server-2022-*") - fallback when SSM parameter unavailable (default: Windows_Server-2022-*)
      ami_owner: string  # AWS account ID that owns the AMI (defaults to "amazon", only used with ami_filter)
      instance_type: string  # Instance type (default: t3.small)
      volume_size: number  # Root volume size in GB (default: 30)
      volume_type: string  # Root volume type (default: gp3)
      count: number  # Number of instances per tenant (default: 1)
      user_data_script: string  # Name of user_data script in scripts/ directory (e.g., "rocky9-ssm-agent.sh") (default: rocky9-ssm-agent.sh)
      subnet_tier: string  # Subnet tier: "public", "private", or "intra" (default: "private")
      associate_public_ip: bool  # Associate public IP address (default: true to match default VPC behavior)
      security_group_ids: []  # list(string) - Additional security group IDs (beyond default compute security group)
      ingress:  # list - Ingress rules (direct SG rules for http, ALB for https)
        - port: number  # Port to allow ingress on
          cidrs: []  # list(string) - CIDR blocks to allow ingress from
          protocol: string  # "http" (direct SG rule) or "https" (ALB with TLS termination) (default: http)
      build: bool  # Build golden AMI via ImageBuilder before launching instances (default: false)
      swap_size: number  # Swap file size in GB (0 = no swap). Useful for memory-constrained instances. (default: 0)
      zram_size: number  # zram (compressed RAM) swap size in GB (0 = none). Absorbs transient memory spikes far faster than disk swap; typically holds 2-3x its size in compressed pages. Takes priority over the disk swapfile. (default: 0)
      mode: string  # Cluster topology: "single" (default) or "1-master" (1 master + N-1 workers)
      cluster_port: number  # Intra-cluster port (creates self-referencing SG rule; required for 1-master mode)
      volumes:  # list
        - name: string  # Unique within the class; used in resource keys and tags
          size: number  # Volume size in GB
          mount_path: string  # Filesystem mount path inside the instance (e.g. "/opt/praxis/build")
          type: string  # EBS volume type (default: gp3)
          iops: number  # Provisioned IOPS (gp3 default 3000)
          throughput: number  # Throughput in MiB/s (gp3 only)
          fs_type: string  # Filesystem to format with on first attach (default: ext4)
          device: string  # AWS device name override; auto-assigned /dev/sd[f-p] if null
      version: string  # Kubernetes version (e.g., "1.34") (default: 1.34)
      support_type: string  # EKS support type: "STANDARD" or "EXTENDED" (default: "STANDARD")
      vpc_id: string  # VPC ID (optional - will create VPC if omitted)
      subnet_ids: []  # list(string) - Subnet IDs (optional - will create subnets if omitted)
      node_groups:  # map - EKS managed node groups
        <key>:
          instance_types: []  # list(string)
          min_size: number
          max_size: number
          desired_size: number
          labels: {}  # map(string)
          taints:  # list
            - key: string
              value: string
              effect: string
      addons: []  # list(string) - EKS addons (e.g., coredns, vpc-cni)
      endpoint_public_access: bool  # Cluster endpoint public access (default: false)
      endpoint_private_access: bool  # Cluster endpoint private access (default: true)
      cluster_admins: []  # list(string) - IAM users/roles for cluster admin access
      container_insights: bool  # Enable CloudWatch Container Insights (default: true)
      description: string  # Description for documentation (max 128 chars, added to AWS tags)
      tags: {}  # map(string) - Additional tags to apply to resources of this class
      applications:  # list
        - script: string  # Script filename in applications/scripts/ (required if type=ssm|user-data)
          params: {}  # map(string) - Parameters passed as environment variables to the script
          type: string  # Deployment type: "ssm" (default), "user-data", "helm", "ansible", or "shell"
          playbook: string  # Playbook directory name in applications/ansible/ (e.g., "redis") (default: redis)
          playbook_file: string  # Playbook filename within directory (default: "playbook.yml")
          chart: string  # Chart name (e.g., "ingress-nginx") (default: ingress-nginx)
          repository: string  # Helm repo URL (e.g., "https://kubernetes.github.io/ingress-nginx") (default: https://kubernetes.github.io/ingress-nginx)
          version: string  # Chart version (e.g., "4.11.3") (default: 4.11.3)
          namespace: string  # Kubernetes namespace (auto-created by compute module) (default: default)
          release_name: string  # Helm release name (defaults to chart name if omitted)
          values: string  # Inline YAML values (multiline string)
          wait: bool  # Wait for resources to be ready (default: true)
          timeout: number  # Timeout in seconds (default: 300)
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./compute/variables.tf:2](./compute/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./compute/variables.tf:7](./compute/variables.tf#L7) |
| `aws_profile` | `string` | No | AWS CLI profile for Helm ECR authentication in local-exec provisioners | [./compute/variables.tf:17](./compute/variables.tf#L17) |
| `valid_tenants` | `list` | No | List of valid active tenants from tenants module (for validation) | [./compute/variables.tf:24](./compute/variables.tf#L24) |
| `networks` | `map` | No | Map of network name to network module outputs (for multi-VPC support) | [./compute/variables.tf:31](./compute/variables.tf#L31) |
| `tenants_by_class` | `map` | No | Map of class name to entitled tenant list (from tenants module) | [./compute/variables.tf:38](./compute/variables.tf#L38) |
| `config` | `map(object)` | No | Compute service configuration - map of class name to class definition | [./compute/variables.tf:45](./compute/variables.tf#L45) |
| `instance_parameters` | `list(object)` | No | Parameter Store definitions for each instance (compute module creates resources) | [./compute/variables.tf:346](./compute/variables.tf#L346) |
| `application_requests` | `list(object)` | No | All application deployment requests from applications module - filtered internally by type | [./compute/variables.tf:360](./compute/variables.tf#L360) |
| `pod_identity_requests` | `list(object)` | No | Pod Identity association requests from upstream modules (e.g., observability) | [./compute/variables.tf:399](./compute/variables.tf#L399) |
| `lb_requests` | `list(object)` | No | NLB requests for EKS services (observability, etc.) - Terraform-managed infrastructure | [./compute/variables.tf:414](./compute/variables.tf#L414) |
| `built_amis` | `map` | No | Map of class name to golden AMI ID (from build module) | [./compute/variables.tf:429](./compute/variables.tf#L429) |
| `standalone_applications` | `any` | No | Standalone application definitions (services.applications) for ImageBuilder inclusion | [./compute/variables.tf:438](./compute/variables.tf#L438) |
| `patch_groups_by_class` | `map` | No | Map of class names to their namespaced patch group names (provided by configuration-management module) | [./compute/variables.tf:446](./compute/variables.tf#L446) |
| `domain_enabled` | `bool` | No | Whether domains module is active (plan-time safe, from config) | [./compute/variables.tf:455](./compute/variables.tf#L455) |
| `domain_zone_id` | `string` | No | Route53 hosted zone ID for DNS records (empty = no domain) | [./compute/variables.tf:461](./compute/variables.tf#L461) |
| `domain_zone_name` | `string` | No | Route53 hosted zone name (e.g., dev-platform.example.com) | [./compute/variables.tf:467](./compute/variables.tf#L467) |
| `domain_certificate_arn` | `string` | No | ACM certificate ARN for HTTPS listeners (empty = no HTTPS) | [./compute/variables.tf:473](./compute/variables.tf#L473) |
| `domain_aliases` | `map` | No | DNS alias map: FQDN -> compute class name (from domains module) | [./compute/variables.tf:479](./compute/variables.tf#L479) |
| `access_iam_role_arns` | `map` | No | IAM role ARNs from access module (keyed by module-purpose) | [./compute/variables.tf:486](./compute/variables.tf#L486) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./compute/variables.tf:492](./compute/variables.tf#L492) |
| `access_instance_profile_names` | `map` | No | Instance profile names from access module (keyed by module-purpose) | [./compute/variables.tf:498](./compute/variables.tf#L498) |
| `preflight_enabled` | `bool` | No | Validate locally required tools (helm/kubectl) before creating EKS resources. Disable for plan-only runs on machines without the tooling. | [./compute/variables.tf:504](./compute/variables.tf#L504) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `instances` | Deployed tenant instances with metadata | [./compute/outputs.tf:6](./compute/outputs.tf#L6) |
| `instance_keys` | List of instance keys derived from config (plan-time safe for for_each) | [./compute/outputs.tf:11](./compute/outputs.tf#L11) |
| `service_instance_keys` | Instance keys for classes with ingress rules (plan-time safe, for service URL filtering) | [./compute/outputs.tf:16](./compute/outputs.tf#L16) |
| `config` | Compute service configuration summary | [./compute/outputs.tf:21](./compute/outputs.tf#L21) |
| `instances_by_tenant` | Instances grouped by tenant code | [./compute/outputs.tf:26](./compute/outputs.tf#L26) |
| `instances_by_class` | Instances grouped by class name - map of class_name => { instance_key => instance_id } | [./compute/outputs.tf:31](./compute/outputs.tf#L31) |
| `eks_clusters` | Deployed EKS clusters with metadata | [./compute/outputs.tf:36](./compute/outputs.tf#L36) |
| `eks_cluster_security_groups` | EKS cluster security group IDs (map: class_name => security_group_id) | [./compute/outputs.tf:41](./compute/outputs.tf#L41) |
| `eks_node_groups` | Deployed EKS node groups with metadata | [./compute/outputs.tf:46](./compute/outputs.tf#L46) |
| `eks_test_commands` | Commands to test EKS cluster connectivity (kubeconfig managed automatically) | [./compute/outputs.tf:51](./compute/outputs.tf#L51) |
| `application_requests` | Application installation requests for applications module | [./compute/outputs.tf:56](./compute/outputs.tf#L56) |
| `cluster_application_requests` | Per-instance cluster application requests for mode: 1-master classes (not fed back to compute) | [./compute/outputs.tf:61](./compute/outputs.tf#L61) |
| `instance_role_arn` | IAM role ARN for compute instances (for S3 bucket policy) | [./compute/outputs.tf:66](./compute/outputs.tf#L66) |
| `instance_role_name` | IAM role name for compute instances (for attaching policies) | [./compute/outputs.tf:71](./compute/outputs.tf#L71) |
| `eks_node_role_name` | EKS node group IAM role name (for attaching policies) | [./compute/outputs.tf:76](./compute/outputs.tf#L76) |
| `alb_dns_names` | Map of instance_key to FQDN for HTTPS ALB instances | [./compute/outputs.tf:81](./compute/outputs.tf#L81) |
| `http_dns_names` | Map of instance_key to FQDN for HTTP instances with domain | [./compute/outputs.tf:86](./compute/outputs.tf#L86) |
| `alias_fqdn_by_class` | Map of compute class name to alias FQDN (first alias per class) | [./compute/outputs.tf:91](./compute/outputs.tf#L91) |
| `lb_dns_names` | NLB DNS names for EKS services (keyed by cluster_class-name) | [./compute/outputs.tf:96](./compute/outputs.tf#L96) |
| `helm_releases` | Deployed Helm releases with metadata and access commands | [./compute/outputs.tf:101](./compute/outputs.tf#L101) |
| `commands` | Standardized operational commands for CLI display and portal actions | [./compute/outputs.tf:106](./compute/outputs.tf#L106) |
| `kubeconfig_ready` | Dependency marker indicating kubeconfig contexts are set up | [./compute/outputs.tf:111](./compute/outputs.tf#L111) |
| `ecs_clusters` | Deployed ECS clusters with metadata | [./compute/outputs.tf:116](./compute/outputs.tf#L116) |
| `volume_requests` | EBS volume + attachment requests for the storage module | [./compute/outputs.tf:121](./compute/outputs.tf#L121) |
| `access_requests` | IAM access requests for the access module (access creates resources, returns ARNs) | [./compute/outputs.tf:126](./compute/outputs.tf#L126) |
| `access_security_groups` | Security groups with rules for the access module (AWS-native format) | [./compute/outputs.tf:131](./compute/outputs.tf#L131) |
| `ecs_test_commands` | Commands to debug ECS clusters, services, and tasks | [./compute/outputs.tf:136](./compute/outputs.tf#L136) |
| `adapter_instances` | Instances run by cloud adapters (type = instance), by cloud, then instance key | [./compute/outputs.tf:142](./compute/outputs.tf#L142) |
| `adoptions` | Existing instances to adopt (import) instead of create, by cloud, then instance key => cloud resource ID | [./compute/outputs.tf:158](./compute/outputs.tf#L158) |

## Module: config

Path: [`./config`](./config)

Configuration resolution via YAML fragments. Loads, deep-merges, and extracts service configurations.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `fragments` | `list` | No |  | [./config/variables.tf:1](./config/variables.tf#L1) |
| `fragment_dirs` | `list` | No | Directories to search for fragment YAML files, in priority order (first match wins). Absolute paths are used verbatim; relative paths resolve against this module. Every dir must exist. | [./config/variables.tf:22](./config/variables.tf#L22) |
| `catalog_dirs` | `list` | No | Directories whose fragments make up the available_fragments catalog, in priority order (first match wins). null = same as fragment_dirs. Lets callers keep test-only dirs searchable but out of catalogs. | [./config/variables.tf:40](./config/variables.tf#L40) |
| `aws_region` | `string` | No | Current AWS region for deployment (used in validation error messages) | [./config/variables.tf:46](./config/variables.tf#L46) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `service_configs` | Final resolved service configurations (fragments merged with union mode for list deduplication) | [./config/outputs.tf:1](./config/outputs.tf#L1) |
| `matrix_configs` | Final resolved matrix configurations (regions, tenants, and future targeting dimensions) | [./config/outputs.tf:6](./config/outputs.tf#L6) |
| `loaded_fragments` | List of fragments that were loaded | [./config/outputs.tf:11](./config/outputs.tf#L11) |
| `fragment_files` | Resolved file path for each selected fragment (name => path), after search-order precedence | [./config/outputs.tf:16](./config/outputs.tf#L16) |
| `available_fragments` | Every fragment found in catalog_dirs (name => path), first match wins. For catalogs, not just the selected fragments. | [./config/outputs.tf:21](./config/outputs.tf#L21) |
| `merged` | Complete merged configuration (includes all top-level keys, not just services) - for debugging | [./config/outputs.tf:26](./config/outputs.tf#L26) |

## Module: configuration-management

Path: [`./configuration-management`](./configuration-management)

Automated configuration management for EC2 instances using AWS Systems Manager.

### Fragment Structure

```yaml
services:
  configuration-management:
    schedule_expression: string  # default: rate(30 minutes)
    parameter_store_prefix: string  # default: /password-rotation
    parameter_username: string  # default: administrator
    s3_output_bucket_enabled: bool  # default: false
    max_concurrency: string  # default: 10%
    max_errors: string  # default: 10%
    compliance_severity: string  # default: HIGH
    existing_instance_role_name: string  # default: AWSSystemsManagerDefaultEC2InstanceManagementRole
    ansible_schedule: string  # default: rate(60 minutes)
    documents:  # map
      <key>:
        enabled: bool  # default: true
        schedule_expression: string
        max_concurrency: string
        max_errors: string
        compliance_severity: string
        targets:  # list
          - key: string
            values: []  # list(string)
        parameters: {}  # map(string)
    patch_management:  # object
      baselines:  # map
        <key>:
          operating_system: string  # "WINDOWS", "AMAZON_LINUX_2023", etc.
          approved_patches_compliance_level: string  # "CRITICAL", "HIGH", "MEDIUM", "LOW"
          approved_patches: []  # list(string)
          rejected_patches: []  # list(string)
          approval_rules:  # list
            - approve_after_days: number
              compliance_level: string
              enable_non_security: bool  # default: false
              patch_filter:  # object
                classification: []  # list(string) - Amazon Linux, RHEL, Rocky, SUSE, etc.
                severity: []  # list(string) - Amazon Linux, RHEL, Rocky, SUSE, etc.
                priority: []  # list(string) - Ubuntu (e.g., "Required", "Important", "Standard", "Optional", "Extra")
                section: []  # list(string) - Ubuntu (e.g., "libs", "kernel", "net", "admin")
          classes: []  # list(string) - Which compute classes use this baseline (empty = wildcard targeting via OS filters)
      maintenance_windows:  # map
        <key>:
          baseline: string  # Reference to baselines map key
          schedule: string  # cron() or rate() expression
          duration: number  # Hours (1-24)
          cutoff: number  # Hours before end to stop new tasks (0 to duration-1)
          enabled: bool  # default: true
          max_concurrency: string  # Max instances to patch concurrently (e.g., "1", "5", "25%", "50%") (default: 25%)
          max_errors: string  # Max errors before stopping (e.g., "1", "5", "10%", "25%") (default: 10%)
          dynamic_targeting:  # object
            platform_name: string  # OS name (e.g., "Rocky Linux")
            platform_version: string  # OS version prefix (e.g., "9" matches 9.0, 9.1, 9.6, etc.)
            update_schedule: string  # How often to refresh target list (default: rate(1 hour))
            max_instances: number  # Limit patching to N instances (controlled rollout). Uses consistent hashing for stable selection with minimal churn (~1 instance change per population change). (default: 50)
            application_filters:  # object
              exclude_patterns: []  # list(string)
              include_patterns: []  # list(string)
          target_tags: {}  # map
          hybrid_targeting:  # object
            tag_key: string
            tag_value: string
    hybrid_activations:  # map
      <key>:
        description: string
        instance_tier: string  # "standard" or "advanced" (default: standard)
        expiration_days: number  # Must be < 30 days (AWS limit) (default: 7)
        registration_limit: number  # default: 10
    associations:  # map
      <key>:
        enabled: bool  # default: true
        document_name: string
        schedule_expression: string
        max_concurrency: string  # Only for Command/Automation documents
        max_errors: string  # Only for Command/Automation documents
        compliance_severity: string
        parameters: {}  # map(string)
        targets:  # list
          - key: string
            values: []  # list(string)
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./configuration-management/variables.tf:2](./configuration-management/variables.tf#L2) |
| `redeploy_triggers` | `map` | No | Map of compute class name to redeploy trigger value; a change forces an immediate ansible-controller CodeBuild run on apply. | [./configuration-management/variables.tf:14](./configuration-management/variables.tf#L14) |
| `reboot_triggers` | `map` | No | Map of compute class name to reboot trigger value; a change force stop/starts the class's instances before the ansible-controller CodeBuild run. | [./configuration-management/variables.tf:26](./configuration-management/variables.tf#L26) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./configuration-management/variables.tf:32](./configuration-management/variables.tf#L32) |
| `aws_profile` | `string` | **Yes** | AWS CLI profile name for output commands | [./configuration-management/variables.tf:42](./configuration-management/variables.tf#L42) |
| `aws_region` | `string` | **Yes** | AWS region for deployment (passed to Ansible playbooks) | [./configuration-management/variables.tf:47](./configuration-management/variables.tf#L47) |
| `config` | `object` | No | Configuration management service configuration | [./configuration-management/variables.tf:54](./configuration-management/variables.tf#L54) |
| `ssm_association_log_bucket` | `string` | No | S3 bucket name for SSM association logs (provided by storage module) | [./configuration-management/variables.tf:461](./configuration-management/variables.tf#L461) |
| `hooks_bucket` | `string` | No | S3 bucket name for hook scripts (provided by storage module) | [./configuration-management/variables.tf:468](./configuration-management/variables.tf#L468) |
| `instances_by_class` | `map` | No | Instances grouped by class name - map of class_name => { instance_key => instance_id } (provided by compute module) | [./configuration-management/variables.tf:475](./configuration-management/variables.tf#L475) |
| `application_requests` | `list(object)` | No | All application deployment requests from applications module - filtered internally by type (ssm, compose, ansible, user-data, helm) | [./configuration-management/variables.tf:483](./configuration-management/variables.tf#L483) |
| `has_application_deployments` | `bool` | No | Whether any application deployments (SSM/Ansible) exist - drives application-scripts bucket request | [./configuration-management/variables.tf:544](./configuration-management/variables.tf#L544) |
| `application_scripts_bucket` | `string` | No | S3 bucket name for application scripts (provided by storage module) | [./configuration-management/variables.tf:551](./configuration-management/variables.tf#L551) |
| `instances_role_name` | `string` | No | IAM role name for compute instances (for attaching S3 access policy) | [./configuration-management/variables.tf:558](./configuration-management/variables.tf#L558) |
| `instances_role_arn` | `string` | No | IAM role ARN for compute instances (for S3 bucket policy) | [./configuration-management/variables.tf:564](./configuration-management/variables.tf#L564) |
| `lambda_requests` | `list(object)` | No | Scheduled Lambda function requests from external modules (dependency inversion) | [./configuration-management/variables.tf:572](./configuration-management/variables.tf#L572) |
| `event_bus_webhooks` | `map` | No | Event bus webhook URLs from portal module (dependency inversion) | [./configuration-management/variables.tf:591](./configuration-management/variables.tf#L591) |
| `aws_sso_start_url` | `string` | No | AWS SSO start URL for console link wrapping | [./configuration-management/variables.tf:598](./configuration-management/variables.tf#L598) |
| `ansible_applications_configured` | `bool` | No | Config-derived flag: are there ansible application requests (used in access_requests to avoid cycle) | [./configuration-management/variables.tf:607](./configuration-management/variables.tf#L607) |
| `access_iam_role_arns` | `map` | No | IAM role ARNs from access module (keyed by module-purpose) | [./configuration-management/variables.tf:614](./configuration-management/variables.tf#L614) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./configuration-management/variables.tf:620](./configuration-management/variables.tf#L620) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `documents` | Deployed SSM documents and their association schedules | [./configuration-management/outputs.tf:5](./configuration-management/outputs.tf#L5) |
| `application_associations` | Application associations created from applications module requests | [./configuration-management/outputs.tf:10](./configuration-management/outputs.tf#L10) |
| `ansible_controller` | Ansible controller CodeBuild project info | [./configuration-management/outputs.tf:15](./configuration-management/outputs.tf#L15) |
| `ansible_playbooks_uploaded` | Ansible playbook files uploaded to S3 by configuration-management | [./configuration-management/outputs.tf:20](./configuration-management/outputs.tf#L20) |
| `config` | Configuration management service settings | [./configuration-management/outputs.tf:25](./configuration-management/outputs.tf#L25) |
| `trigger_execution` | Commands to manually trigger association execution immediately (bypasses schedule) | [./configuration-management/outputs.tf:30](./configuration-management/outputs.tf#L30) |
| `check_execution_status` | Commands to view association execution history and status | [./configuration-management/outputs.tf:35](./configuration-management/outputs.tf#L35) |
| `instance_parameters` | Parameter Store definitions for EC2 instances (compute module creates resources) | [./configuration-management/outputs.tf:40](./configuration-management/outputs.tf#L40) |
| `bucket_requests` | S3 bucket definitions for storage module (storage module creates resources) | [./configuration-management/outputs.tf:45](./configuration-management/outputs.tf#L45) |
| `patch_management_enabled` | Whether patch management is enabled | [./configuration-management/outputs.tf:50](./configuration-management/outputs.tf#L50) |
| `patch_management_summary` | Summary of patch management configuration | [./configuration-management/outputs.tf:55](./configuration-management/outputs.tf#L55) |
| `patch_management_by_class` | Per-class patch management configuration for portal scorecard | [./configuration-management/outputs.tf:60](./configuration-management/outputs.tf#L60) |
| `baselines` | Patch baselines with their class mappings | [./configuration-management/outputs.tf:65](./configuration-management/outputs.tf#L65) |
| `patch_groups_by_class` | Map of class names to their namespaced patch group names for instance tagging | [./configuration-management/outputs.tf:70](./configuration-management/outputs.tf#L70) |
| `commands` | Standardized operational commands for CLI display and portal actions | [./configuration-management/outputs.tf:75](./configuration-management/outputs.tf#L75) |
| `docker_test_commands` | Single command to test hybrid activation in Docker (run from terraform/ directory) | [./configuration-management/outputs.tf:80](./configuration-management/outputs.tf#L80) |
| `access_requests` | IAM access requests for the access module (access creates resources, returns ARNs) | [./configuration-management/outputs.tf:85](./configuration-management/outputs.tf#L85) |
| `event_bus_requests` | Event bus webhook subscription requests (portal creates webhooks) | [./configuration-management/outputs.tf:90](./configuration-management/outputs.tf#L90) |

## Module: domains

Path: [`./domains`](./domains)

Route53 zone lookup and ACM wildcard certificate provisioning with DNS validation.

### Fragment Structure

```yaml
services:
  domains:
    zone: string  # Route53 hosted zone name (e.g., "dev-platform.example.com")
    aliases: {}  # map(string) - Additional DNS records: FQDN -> compute class name (e.g., "arc.src.eco" -> "praxis-arc")
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./domains/variables.tf:1](./domains/variables.tf#L1) |
| `config` | `object` | No | Domains service configuration from fragments (services.domains) | [./domains/variables.tf:6](./domains/variables.tf#L6) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `zone_id` | Route53 hosted zone ID | [./domains/outputs.tf:5](./domains/outputs.tf#L5) |
| `zone_name` | Route53 hosted zone name (e.g., dev-platform.example.com) | [./domains/outputs.tf:10](./domains/outputs.tf#L10) |
| `certificate_arn` | Validated ACM wildcard certificate ARN | [./domains/outputs.tf:15](./domains/outputs.tf#L15) |
| `aliases` | DNS alias map: FQDN -> compute class name | [./domains/outputs.tf:20](./domains/outputs.tf#L20) |

## Module: hashing

Path: [`./hashing`](./hashing)

Deterministic namespace generation for parallel deployments.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `algorithm` | `string` | No | Namespace generation algorithm: 'pet' or 'pokeform' | [./hashing/variables.tf:1](./hashing/variables.tf#L1) |
| `seed` | `string` | No | Seed value for deterministic name generation (pokeform only) | [./hashing/variables.tf:12](./hashing/variables.tf#L12) |
| `length` | `number` | No | Length parameter for random_pet (pet only) | [./hashing/variables.tf:18](./hashing/variables.tf#L18) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `id` | The generated namespace identifier | [./hashing/outputs.tf:1](./hashing/outputs.tf#L1) |

## Module: iopacs

Path: [`./iopacs`](./iopacs)

(WIP) Domain orchestration for IOPACS medical imaging PACS deployments using dependency inversion pattern.

### Fragment Structure

```yaml
services:
  iopacs:
    <key>:
      maestro:  # object
        pacs_version: string  # e.g., "PACS-5-8-1-R32"
        iv_version: string  # e.g., "5-8-1-R32" (defaults to pacs_version)
        orchestrator_class: string  # Compute class that hosts the Maestro orchestrator
        client_code: string  # Client code for distribute.cfg (default: PLATFORMER)
      compute:  # map
        <key>:
          type: string  # "ec2" or "eks"
          server_type: string
          ami_filter: string
          ami_owner: string
          instance_type: string  # default: t3.small
          volume_size: number  # default: 30
          volume_type: string  # default: gp3
          count: number  # default: 1
          user_data_script: string
          subnet_tier: string
          associate_public_ip: bool  # default: true
          security_group_ids: []  # list(string)
          ingress:  # list
            - port: number
              cidrs: []  # list(string)
              protocol: string  # default: http
          version: string
          support_type: string  # default: STANDARD
          vpc_id: string
          subnet_ids: []  # list(string)
          node_groups:  # map
            <key>:
              instance_types: []  # list(string)
              min_size: number
              max_size: number
              desired_size: number
              labels: {}  # map(string)
              taints:  # list
                - key: string
                  value: string
                  effect: string
          addons: []  # list(string)
          endpoint_public_access: bool  # default: false
          endpoint_private_access: bool  # default: true
          cluster_admins: []  # list(string)
          description: string
          tags: {}  # map(string)
          network_name: string
          applications:  # list
            - script: string
              params: {}  # map(string)
              type: string  # default: ssm
              playbook: string
              playbook_file: string
              chart: string
              repository: string
              version: string
              namespace: string  # default: default
              release_name: string
              values: string
              wait: bool  # default: true
              timeout: number  # default: 300
      rds:  # object
        lifimage_cns:  # object
          engine_version: string
          instance_class: string
          instances: number
          database_name: string
          deletion_protection: bool  # default: false
          backup_retention_period: number  # default: 7
      s3:  # list
        - purpose: string
          versioning: bool  # default: false
          lifecycle: {}  # map
          retention_days: number
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `tenants_by_deployment` | `map` | No | Map of deployment name to entitled tenant list (from tenants module) | [./iopacs/variables.tf:5](./iopacs/variables.tf#L5) |
| `config` | `map(object)` | No | IOPACS deployment configurations - map of deployment name to deployment config | [./iopacs/variables.tf:13](./iopacs/variables.tf#L13) |
| `namespace` | `string` | **Yes** | Namespace for resource naming | [./iopacs/variables.tf:110](./iopacs/variables.tf#L110) |
| `networks` | `map` | **Yes** | Available networks from networking module | [./iopacs/variables.tf:115](./iopacs/variables.tf#L115) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `compute_class_requests` | Compute class definitions for the compute module (prefixed with deployment name) | [./iopacs/outputs.tf:6](./iopacs/outputs.tf#L6) |
| `rds_cluster_requests` | RDS Aurora cluster requests for storage module | [./iopacs/outputs.tf:22](./iopacs/outputs.tf#L22) |
| `bucket_requests` | S3 bucket requests for storage module | [./iopacs/outputs.tf:27](./iopacs/outputs.tf#L27) |
| `elasticache_cluster_requests` | ElastiCache cluster requests for storage module (future) | [./iopacs/outputs.tf:32](./iopacs/outputs.tf#L32) |
| `config` | IOPACS configuration summary | [./iopacs/outputs.tf:38](./iopacs/outputs.tf#L38) |
| `access_security_groups` | Security groups with rules for the access module (AWS-native format) | [./iopacs/outputs.tf:50](./iopacs/outputs.tf#L50) |
| `maestro` | Maestro configuration per deployment (for bootstrap playbook parameterization) | [./iopacs/outputs.tf:56](./iopacs/outputs.tf#L56) |

## Module: iorchestrator

Path: [`./iorchestrator`](./iorchestrator)

Domain orchestration module for IOrchestrator (IO Cloud / SaaSApp) deployments on AWS ECS Fargate.

### Fragment Structure

```yaml
services:
  iorchestrator:
    <key>:
        cpu: number
        memory: number
        image: string  # ECR image tag from source repo (e.g., "saasapp-5.2.0-alpha...")
        desired_count: number  # default: 1
        port: number  # Container port
        architecture: string  # CPU architecture: X86_64 or ARM64 (default: X86_64)
        protocol: string  # Target group protocol: HTTP or HTTPS (default: HTTP)
        environment: {}  # map(string) - User overrides for environment variables (module synthesizes defaults)
      ecr_source_profile: string  # default: acme-saasapp-cloud-dev
      ecr_source_account_id: string  # default: 666666666666
      ecr_source_region: string  # default: us-east-1
      ecr_source_repo: string  # default: saas-us-east-1-deploymentecrrepository-7dc3wtgyh2tn
      rds:  # object
        engine: string  # default: sqlserver-se
        engine_version: string
        instance_class: string
        allocated_storage: number
        storage_type: string  # default: gp3
        multi_az: bool  # default: false
        deletion_protection: bool  # default: true
        backup_retention_period: number  # default: 7
      s3:  # list
        - purpose: string
          lifecycle_days: number  # default: 90
      network: string
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./iorchestrator/variables.tf:4](./iorchestrator/variables.tf#L4) |
| `aws_account_id` | `string` | **Yes** | AWS account ID | [./iorchestrator/variables.tf:9](./iorchestrator/variables.tf#L9) |
| `aws_region` | `string` | **Yes** | AWS region for ECR image URIs | [./iorchestrator/variables.tf:19](./iorchestrator/variables.tf#L19) |
| `aws_profile` | `string` | **Yes** | AWS profile for destination ECR authentication | [./iorchestrator/variables.tf:24](./iorchestrator/variables.tf#L24) |
| `tenants_by_deployment` | `map` | No | Map of deployment name to entitled tenant list (from tenants module) | [./iorchestrator/variables.tf:31](./iorchestrator/variables.tf#L31) |
| `config` | `map(object)` | No | IOrchestrator deployment configurations - map of deployment name to deployment config | [./iorchestrator/variables.tf:39](./iorchestrator/variables.tf#L39) |
| `networks` | `any` | **Yes** | Network module outputs | [./iorchestrator/variables.tf:84](./iorchestrator/variables.tf#L84) |
| `ecs_clusters` | `any` | No | ECS clusters from compute module (keyed by purpose) | [./iorchestrator/variables.tf:89](./iorchestrator/variables.tf#L89) |
| `rds_instances` | `any` | No | RDS instances from storage module (keyed by purpose) | [./iorchestrator/variables.tf:96](./iorchestrator/variables.tf#L96) |
| `s3_buckets` | `map` | No | S3 bucket names from storage module (keyed by purpose) | [./iorchestrator/variables.tf:103](./iorchestrator/variables.tf#L103) |
| `access_iam_role_arns` | `map` | No | IAM role ARNs from access module (keyed by module-purpose) | [./iorchestrator/variables.tf:110](./iorchestrator/variables.tf#L110) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./iorchestrator/variables.tf:116](./iorchestrator/variables.tf#L116) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `rds_cluster_requests` | RDS cluster requests for storage module (SQL Server standalone instances) | [./iorchestrator/outputs.tf:3](./iorchestrator/outputs.tf#L3) |
| `bucket_requests` | S3 bucket requests for storage module | [./iorchestrator/outputs.tf:8](./iorchestrator/outputs.tf#L8) |
| `compute_class_requests` | IOrchestrator deployment ${deploy_name} | [./iorchestrator/outputs.tf:15](./iorchestrator/outputs.tf#L15) |
| `config` | IOrchestrator configuration summary | [./iorchestrator/outputs.tf:32](./iorchestrator/outputs.tf#L32) |
| `access_requests` | IAM access requests for the access module (access creates resources, returns ARNs) | [./iorchestrator/outputs.tf:47](./iorchestrator/outputs.tf#L47) |
| `access_security_groups` | Security groups with rules for the access module (AWS-native format) | [./iorchestrator/outputs.tf:53](./iorchestrator/outputs.tf#L53) |
| `alb_urls` | ALB DNS names per deployment (use these to access services) | [./iorchestrator/outputs.tf:59](./iorchestrator/outputs.tf#L59) |
| `ecs_clusters` | ECS cluster ARNs per deployment | [./iorchestrator/outputs.tf:68](./iorchestrator/outputs.tf#L68) |

## Module: ioshare

Path: [`./ioshare`](./ioshare)

Domain orchestration module for Ioshare medical imaging platform.

### Fragment Structure

```yaml
services:
  ioshare:
    <key>:
      compute:  # object
        type: string  # "ec2" or "eks"
        ami_filter: string
        ami_owner: string
        instance_type: string  # default: t3.small
        volume_size: number  # default: 30
        volume_type: string  # default: gp3
        count: number  # default: 1
        user_data_script: string
        subnet_tier: string
        associate_public_ip: bool  # default: true
        security_group_ids: []  # list(string)
        ingress:  # list
          - port: number
            cidrs: []  # list(string)
            protocol: string  # default: http
        version: string
        support_type: string  # default: STANDARD
        vpc_id: string
        subnet_ids: []  # list(string)
        node_groups:  # map
          <key>:
            instance_types: []  # list(string)
            min_size: number
            max_size: number
            desired_size: number
            labels: {}  # map(string)
            taints:  # list
              - key: string
                value: string
                effect: string
        addons: []  # list(string)
        endpoint_public_access: bool  # default: false
        endpoint_private_access: bool  # default: true
        cluster_admins: []  # list(string)
        description: string
        tags: {}  # map(string)
        network_name: string
        applications:  # list
          - script: string
            params: {}  # map(string)
            type: string  # default: ssm
            playbook: string
            playbook_file: string
            chart: string
            repository: string
            version: string
            namespace: string  # default: default
            release_name: string
            values: string
            wait: bool  # default: true
            timeout: number  # default: 300
      rds:  # object
        services:  # object
          engine_version: string
          instance_class: string
          instances: number  # default: 2
        storage:  # object
          engine_version: string
          instance_class: string
          instances: number  # default: 2
      elasticache:  # object
        services:  # object
          engine: string  # default: valkey
          engine_version: string
          node_type: string
          num_cache_nodes: number  # default: 1
          transit_encryption_enabled: bool  # default: false
        storage:  # object
          engine: string  # default: valkey
          engine_version: string
          node_type: string
          num_cache_nodes: number  # default: 1
          transit_encryption_enabled: bool  # default: false
        memcached:  # object
          engine: string  # default: memcached
          engine_version: string
          node_type: string
          num_cache_nodes: number  # default: 1
          transit_encryption_enabled: bool  # default: false
      ecr_registry: string  # default: 777777777777.dkr.ecr.us-east-2.amazonaws.com
      network: string
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./ioshare/variables.tf:2](./ioshare/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID | [./ioshare/variables.tf:7](./ioshare/variables.tf#L7) |
| `tenants_by_deployment` | `map` | No | Map of deployment name to entitled tenant list (from tenants module) | [./ioshare/variables.tf:19](./ioshare/variables.tf#L19) |
| `config` | `map(object)` | No | Ioshare deployment configurations - map of deployment name to deployment config | [./ioshare/variables.tf:27](./ioshare/variables.tf#L27) |
| `networks` | `any` | **Yes** | Network module outputs | [./ioshare/variables.tf:136](./ioshare/variables.tf#L136) |
| `compute_security_groups` | `map` | No | Compute module security groups (for DB/cache access) | [./ioshare/variables.tf:142](./ioshare/variables.tf#L142) |
| `rds_clusters` | `any` | No | RDS clusters from storage module | [./ioshare/variables.tf:149](./ioshare/variables.tf#L149) |
| `elasticache_clusters` | `any` | No | ElastiCache clusters from storage module | [./ioshare/variables.tf:156](./ioshare/variables.tf#L156) |
| `s3_buckets` | `map` | No | S3 buckets from storage module | [./ioshare/variables.tf:162](./ioshare/variables.tf#L162) |
| `efs_filesystems` | `any` | No | EFS filesystems from storage module | [./ioshare/variables.tf:168](./ioshare/variables.tf#L168) |
| `storage_enabled` | `bool` | No | Whether the storage module is active (plan-time-safe guard for SG rule for_each) | [./ioshare/variables.tf:175](./ioshare/variables.tf#L175) |
| `storage_rds_security_group_id` | `string` | No | RDS security group ID from storage module | [./ioshare/variables.tf:181](./ioshare/variables.tf#L181) |
| `storage_elasticache_security_group_id` | `string` | No | ElastiCache security group ID from storage module | [./ioshare/variables.tf:187](./ioshare/variables.tf#L187) |
| `instance_role_name` | `string` | No | IAM role name for compute instances (for attaching ECR pull permissions) | [./ioshare/variables.tf:194](./ioshare/variables.tf#L194) |
| `eks_node_role_name` | `string` | No | EKS node group IAM role name for ECR permissions | [./ioshare/variables.tf:201](./ioshare/variables.tf#L201) |
| `kubeconfig_ready` | `any` | No | Map from compute module indicating kubeconfig contexts are ready | [./ioshare/variables.tf:208](./ioshare/variables.tf#L208) |
| `eks_cluster_security_groups` | `map` | No | EKS cluster security groups from compute module (map: class_name => security_group_id) | [./ioshare/variables.tf:215](./ioshare/variables.tf#L215) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `rds_cluster_requests` | RDS Aurora cluster requests for storage module | [./ioshare/outputs.tf:3](./ioshare/outputs.tf#L3) |
| `elasticache_cluster_requests` | ElastiCache cluster requests for storage module | [./ioshare/outputs.tf:8](./ioshare/outputs.tf#L8) |
| `bucket_requests` | S3 bucket requests for storage module | [./ioshare/outputs.tf:13](./ioshare/outputs.tf#L13) |
| `compute_class_requests` | Compute class definitions for the compute module (deployment name = class name) | [./ioshare/outputs.tf:20](./ioshare/outputs.tf#L20) |
| `config` | Ioshare configuration summary | [./ioshare/outputs.tf:30](./ioshare/outputs.tf#L30) |
| `storage_endpoints` | Storage backend endpoints per deployment-tenant | [./ioshare/outputs.tf:42](./ioshare/outputs.tf#L42) |
| `ansible_bucket_request` | Ansible playbooks for Ioshare deployment | [./ioshare/outputs.tf:59](./ioshare/outputs.tf#L59) |
| `helm_application_requests` | Helm chart deployment requests for EKS compute | [./ioshare/outputs.tf:69](./ioshare/outputs.tf#L69) |
| `eks_deployment_tenants` | EKS deployment-tenant pairs for URL generation | [./ioshare/outputs.tf:75](./ioshare/outputs.tf#L75) |
| `frontend_service_urls` | Frontend service LoadBalancer URLs per deployment-tenant | [./ioshare/outputs.tf:81](./ioshare/outputs.tf#L81) |

## Module: legacy

Path: [`./legacy`](./legacy)

Disposable EC2 instance with Atlantis pre-built via Packer.

### Fragment Structure

```yaml
services:
  legacy:
    instance_type: string  # 8 vCPU, 32GB RAM - Fast builds (default: m6i.2xlarge)
    root_volume_size: number  # default: 40
    enable_public_ip: bool  # Default true for testing - simplifies connectivity
    atlantis_repo_allowlist: []  # list(string)
    atlantis_port: number  # Changed to port 80 for corporate firewall compatibility (default: 80)
    enable_ssh: bool  # default: false
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./legacy/variables.tf:2](./legacy/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./legacy/variables.tf:7](./legacy/variables.tf#L7) |
| `config` | `object` | No | Legacy Atlantis service configuration | [./legacy/variables.tf:19](./legacy/variables.tf#L19) |
| `access_iam_role_arns` | `map` | No | IAM role ARNs from access module (keyed by module-purpose) | [./legacy/variables.tf:38](./legacy/variables.tf#L38) |
| `access_iam_role_names` | `map` | No | IAM role names from access module (keyed by module-purpose) | [./legacy/variables.tf:44](./legacy/variables.tf#L44) |
| `access_instance_profile_names` | `map` | No | Instance profile names from access module (keyed by module-purpose) | [./legacy/variables.tf:50](./legacy/variables.tf#L50) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `instance_id` | EC2 instance ID | [./legacy/outputs.tf:2](./legacy/outputs.tf#L2) |
| `instance_arn` | EC2 instance ARN | [./legacy/outputs.tf:7](./legacy/outputs.tf#L7) |
| `instance_private_ip` | Private IP address of the instance | [./legacy/outputs.tf:12](./legacy/outputs.tf#L12) |
| `instance_private_dns` | Private DNS name of the instance | [./legacy/outputs.tf:17](./legacy/outputs.tf#L17) |
| `instance_public_ip` | Public IP address of the instance (if enabled) | [./legacy/outputs.tf:22](./legacy/outputs.tf#L22) |
| `instance_public_dns` | Public DNS name of the instance (if enabled) | [./legacy/outputs.tf:27](./legacy/outputs.tf#L27) |
| `atlantis_url` | Atlantis UI URL (use public DNS) | [./legacy/outputs.tf:33](./legacy/outputs.tf#L33) |
| `atlantis_web_username` | Atlantis web UI username | [./legacy/outputs.tf:38](./legacy/outputs.tf#L38) |
| `atlantis_web_password` | Atlantis web UI password (auto-generated) | [./legacy/outputs.tf:43](./legacy/outputs.tf#L43) |
| `atlantis_image` | Atlantis container image used | [./legacy/outputs.tf:48](./legacy/outputs.tf#L48) |
| `ami_id` | AMI ID used for this instance (built by Packer) | [./legacy/outputs.tf:53](./legacy/outputs.tf#L53) |
| `ami_name` | AMI name used for this instance | [./legacy/outputs.tf:58](./legacy/outputs.tf#L58) |
| `security_group_id` | Security group ID for the Atlantis instance | [./legacy/outputs.tf:67](./legacy/outputs.tf#L67) |
| `iam_role_name` | IAM role name for the instance | [./legacy/outputs.tf:73](./legacy/outputs.tf#L73) |
| `iam_role_arn` | IAM role ARN for the instance | [./legacy/outputs.tf:78](./legacy/outputs.tf#L78) |
| `iam_instance_profile_name` | IAM instance profile name | [./legacy/outputs.tf:83](./legacy/outputs.tf#L83) |
| `access_requests` | IAM role for legacy Atlantis EC2 instance (AdministratorAccess) | [./legacy/outputs.tf:89](./legacy/outputs.tf#L89) |
| `ssm_connect_command` | AWS CLI command to connect via SSM Session Manager | [./legacy/outputs.tf:109](./legacy/outputs.tf#L109) |
| `systemd_logs_command` | Command to view Atlantis systemd service logs via SSM | [./legacy/outputs.tf:114](./legacy/outputs.tf#L114) |
| `container_logs_command` | Command to view Atlantis container logs via SSM | [./legacy/outputs.tf:119](./legacy/outputs.tf#L119) |
| `container_status_command` | Command to check Atlantis container status via SSM | [./legacy/outputs.tf:124](./legacy/outputs.tf#L124) |

## Module: networking

Path: [`./networking`](./networking)

VPC and subnet management with deterministic CIDR allocation.

### Fragment Structure

```yaml
services:
  networking:
    base_cidr: string  # default: 10.0.0.0/8
    allocation_method: string  # default, deterministic, or explicit
    explicit_cidr: string  # Used when allocation_method = "explicit"
    az_count: number  # default: 3
    az_selection: string  # alphabetical, all, or explicit (default: alphabetical)
    explicit_azs: []  # list(string) - Used when az_selection = "explicit"
    max_azs: number  # Maximum AZs to use (for cost control) (default: 3)
    subnet_topology:  # map
      <key>:
        cidr_newbits: number  # Additional bits for subnet mask (/16 VPC → /24 = 8 bits)
        offset: number  # Starting offset in CIDR space
        nat_gateway: bool  # Create NAT gateway for this tier (default: false)
        internet_gateway: bool  # Create Internet gateway for this tier (default: false)
        map_public_ip_on_launch: bool  # Auto-assign public IPs (default: false)
        isolated: bool  # No internet routing (default: false)
        tags: {}  # map(string)
    connectivity:  # object
      mode: string  # isolated, privatelink, or transit-gateway (default: isolated)
    vpc_endpoints:  # list
      - service: string  # s3, ec2, ecr.api, ecr.dkr, logs, etc.
        type: string  # gateway or interface
    enable_dns_hostnames: bool  # default: true
    enable_dns_support: bool  # default: true
    enable_nat_gateway: bool  # Global NAT gateway toggle (default: true)
    tags: {}  # map(string)
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./networking/variables.tf:2](./networking/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID (used for deterministic CIDR allocation) | [./networking/variables.tf:7](./networking/variables.tf#L7) |
| `network_name` | `string` | **Yes** | Name of this network (for tagging and identification in multi-VPC scenarios) | [./networking/variables.tf:17](./networking/variables.tf#L17) |
| `config` | `object` | No | Network service configuration | [./networking/variables.tf:23](./networking/variables.tf#L23) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `vpc` | VPC metadata | [./networking/outputs.tf:5](./networking/outputs.tf#L5) |
| `subnets_by_tier` | Subnets grouped by tier (private/public/intra) with all subnet IDs and CIDRs | [./networking/outputs.tf:10](./networking/outputs.tf#L10) |
| `all_subnets` | Complete subnet inventory with metadata | [./networking/outputs.tf:15](./networking/outputs.tf#L15) |
| `nat_gateways` | NAT Gateway Elastic IPs for egress traffic allowlisting | [./networking/outputs.tf:20](./networking/outputs.tf#L20) |
| `internet_gateway` | Internet Gateway metadata | [./networking/outputs.tf:25](./networking/outputs.tf#L25) |
| `route_tables` | Route table IDs by type | [./networking/outputs.tf:30](./networking/outputs.tf#L30) |
| `cidr_allocation` | CIDR allocation metadata | [./networking/outputs.tf:35](./networking/outputs.tf#L35) |
| `availability_zones` | Availability zone selection metadata | [./networking/outputs.tf:40](./networking/outputs.tf#L40) |
| `network_summary` | High-level network configuration summary | [./networking/outputs.tf:45](./networking/outputs.tf#L45) |

## Module: observability

Path: [`./observability`](./observability)

LGTM stack (Loki, Grafana, Tempo, Mimir) for centralized logging and observability.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./observability/variables.tf:2](./observability/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./observability/variables.tf:7](./observability/variables.tf#L7) |
| `aws_region` | `string` | **Yes** | AWS region for constructing ARNs | [./observability/variables.tf:17](./observability/variables.tf#L17) |
| `config` | `any` | No | Observability stack configuration (components, agent, compute) | [./observability/variables.tf:23](./observability/variables.tf#L23) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `compute_class_requests` | EKS cluster definition for the observability stack (merged into effective_compute_config) | [./observability/outputs.tf:3](./observability/outputs.tf#L3) |
| `bucket_requests` | S3 bucket requests for Loki storage (chunks + ruler) | [./observability/outputs.tf:8](./observability/outputs.tf#L8) |
| `helm_application_requests` | Helm chart deployment requests for Loki and Grafana | [./observability/outputs.tf:13](./observability/outputs.tf#L13) |
| `alloy_application_requests` | Ansible application requests for Grafana Alloy agent deployment to EC2 | [./observability/outputs.tf:18](./observability/outputs.tf#L18) |
| `pod_identity_requests` | Pod Identity requests for EKS workloads needing IAM access (e.g., Loki S3) | [./observability/outputs.tf:23](./observability/outputs.tf#L23) |
| `lb_requests` | NLB requests for Terraform-managed load balancers (Loki gateway, Grafana) | [./observability/outputs.tf:28](./observability/outputs.tf#L28) |
| `alloy_helm_template` | Alloy Helm template for non-observability EKS clusters (LOKI_PUSH_ENDPOINT/MIMIR_REMOTE_WRITE_ENDPOINT/CLUSTER_NAME placeholders) | [./observability/outputs.tf:33](./observability/outputs.tf#L33) |
| `kube_state_metrics_helm_template` | kube-state-metrics Helm template for non-observability EKS clusters | [./observability/outputs.tf:38](./observability/outputs.tf#L38) |
| `prometheus_node_exporter_helm_template` | prometheus-node-exporter Helm template for non-observability EKS clusters | [./observability/outputs.tf:43](./observability/outputs.tf#L43) |

## Module: portal

Path: [`./portal`](./portal)

Ephemeral Port.io integration for compute instance catalog visualization and self-service actions.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./portal/variables.tf:1](./portal/variables.tf#L1) |
| `subspace` | `string` | **Yes** | Shared portal namespace inherited from the default workspace. Matches namespace when in the default workspace; diverges in named workspaces. Used to share blueprints, pages, and scorecard without duplicating them. | [./portal/variables.tf:6](./portal/variables.tf#L6) |
| `is_default_workspace` | `bool` | No | True when running in the default Terraform workspace. Drives is_subspace: shared Port.io resources (blueprints, pages, scorecards) are only managed by the default workspace. | [./portal/variables.tf:11](./portal/variables.tf#L11) |
| `teams` | `list` | No | Port.io teams to scope all resource permissions to | [./portal/variables.tf:17](./portal/variables.tf#L17) |
| `owner` | `string` | No | Team or individual responsible for this infrastructure (used to scope the page into a Port folder) | [./portal/variables.tf:23](./portal/variables.tf#L23) |
| `compute_instances` | `map(object)` | No | Compute instance inventory from compute module | [./portal/variables.tf:29](./portal/variables.tf#L29) |
| `eks_clusters` | `map(object)` | No | EKS cluster inventory from compute module | [./portal/variables.tf:44](./portal/variables.tf#L44) |
| `ecs_clusters` | `map(object)` | No | ECS cluster inventory from compute module | [./portal/variables.tf:54](./portal/variables.tf#L54) |
| `port_client_id` | `string` | **Yes** | Port.io API client ID | [./portal/variables.tf:64](./portal/variables.tf#L64) |
| `port_secret` | `string` | **Yes** | Port.io API client secret | [./portal/variables.tf:70](./portal/variables.tf#L70) |
| `port_org_id` | `string` | **Yes** | Port.io organization ID | [./portal/variables.tf:76](./portal/variables.tf#L76) |
| `aws_profile` | `string` | **Yes** | AWS profile for credentials passthrough to Docker containers | [./portal/variables.tf:81](./portal/variables.tf#L81) |
| `aws_sso_start_url` | `string` | No | AWS SSO start URL for console auto-login (e.g., https://d-1234567890.awsapps.com/start) | [./portal/variables.tf:86](./portal/variables.tf#L86) |
| `patch_management_enabled` | `bool` | No | Indicates if any patch management is configured (class-based or wildcard) | [./portal/variables.tf:92](./portal/variables.tf#L92) |
| `patch_management_by_class` | `map(object)` | No | Per-class patch management configuration from configuration-management module | [./portal/variables.tf:98](./portal/variables.tf#L98) |
| `commands` | `list(object)` | No | Standardized operational commands from all modules for portal actions and CLI display | [./portal/variables.tf:109](./portal/variables.tf#L109) |
| `tenant_entitlements` | `map` | No | Map of tenant codes to their entitlement lists | [./portal/variables.tf:126](./portal/variables.tf#L126) |
| `service_urls` | `map(object)` | No | Unified service URL registry from root module (service, module, tenants, deployment, metadata) | [./portal/variables.tf:132](./portal/variables.tf#L132) |
| `fragments` | `list` | No | List of fragment names loaded for this deployment | [./portal/variables.tf:145](./portal/variables.tf#L145) |
| `fragment_files` | `map` | No | Every available fragment (name => path) across user fragment_paths and fragments/, first match wins. Drives the fragment catalog. | [./portal/variables.tf:151](./portal/variables.tf#L151) |
| `event_bus_requests` | `list(object)` | No | Event bus webhook subscription requests from modules (dependency inversion) | [./portal/variables.tf:157](./portal/variables.tf#L157) |
| `artifact_requests` | `list(object)` | No | Artifact registry entries from modules (dependency inversion). Supports archives, docker images, helm charts, and golden images. | [./portal/variables.tf:168](./portal/variables.tf#L168) |
| `storage_requests` | `list(object)` | No | Storage resource catalog entries from storage module (dependency inversion). Populated from storage.inventory output. | [./portal/variables.tf:182](./portal/variables.tf#L182) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `entity_count` | Number of Port.io entities created | [./portal/outputs.tf:1](./portal/outputs.tf#L1) |
| `entity_identifiers` | List of created entity identifiers | [./portal/outputs.tf:6](./portal/outputs.tf#L6) |
| `portal_url` | URL to view namespace-scoped page in Port.io | [./portal/outputs.tf:11](./portal/outputs.tf#L11) |
| `page_identifier` | Port.io page identifier | [./portal/outputs.tf:16](./portal/outputs.tf#L16) |
| `lambda_requests` | Scheduled Lambda definitions for configuration-management module to create | [./portal/outputs.tf:21](./portal/outputs.tf#L21) |
| `event_bus_webhooks` | Event bus webhook URLs by purpose (modules post events here) | [./portal/outputs.tf:26](./portal/outputs.tf#L26) |

## Module: preflight

Path: [`./preflight`](./preflight)

Reusable dependency validation utilities for checking CLI tool availability.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `required_tools` | `map(object)` | No | Map of tool checks with check type and commands to verify | [./preflight/variables.tf:1](./preflight/variables.tf#L1) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `results` | Map of tool names to availability status (true/false strings) | [./preflight/outputs.tf:1](./preflight/outputs.tf#L1) |

## Module: resolver

Path: [`./resolver`](./resolver)

Dependency resolution engine. Determines which modules need to be enabled based on service configurations.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `service_configs` | `any` | **Yes** | Resolved service configurations from config module (used to analyze dependencies) | [./resolver/variables.tf:1](./resolver/variables.tf#L1) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `enabled` | Map of module name to enabled status | [./resolver/outputs.tf:1](./resolver/outputs.tf#L1) |
| `storage` | Enable storage module (explicitly configured or needed by other modules) | [./resolver/outputs.tf:6](./resolver/outputs.tf#L6) |
| `compute` | Enable compute module (explicitly configured or needed by other modules) | [./resolver/outputs.tf:11](./resolver/outputs.tf#L11) |
| `configuration_management` | Enable configuration-management module (explicitly configured) | [./resolver/outputs.tf:16](./resolver/outputs.tf#L16) |
| `domains` | Enable domains module (explicitly configured) | [./resolver/outputs.tf:21](./resolver/outputs.tf#L21) |
| `secrets` | Enable secrets module (explicitly configured) | [./resolver/outputs.tf:26](./resolver/outputs.tf#L26) |
| `legacy` | Enable legacy module (explicitly configured) | [./resolver/outputs.tf:31](./resolver/outputs.tf#L31) |
| `clairevoyance` | Enable clairevoyance module (explicitly configured) | [./resolver/outputs.tf:36](./resolver/outputs.tf#L36) |
| `applications` | Enable applications module (auto-enabled when compute has applications) | [./resolver/outputs.tf:41](./resolver/outputs.tf#L41) |
| `ioshare` | Enable ioshare module (explicitly configured) | [./resolver/outputs.tf:46](./resolver/outputs.tf#L46) |
| `iopacs` | Enable iopacs module (explicitly configured) | [./resolver/outputs.tf:51](./resolver/outputs.tf#L51) |
| `iorchestrator` | Enable iorchestrator module (explicitly configured) | [./resolver/outputs.tf:56](./resolver/outputs.tf#L56) |
| `portal` | Enable portal module (explicit opt-in required) | [./resolver/outputs.tf:61](./resolver/outputs.tf#L61) |
| `observability` | Enable observability module (explicitly configured) | [./resolver/outputs.tf:66](./resolver/outputs.tf#L66) |
| `arcbot` | Enable arcbot module (explicitly configured) | [./resolver/outputs.tf:71](./resolver/outputs.tf#L71) |

## Module: root

Path: [`.`](.)

_Self-service framework for {{ .user.firstName }}._

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `preflight_enabled` | `bool` | No | Validate locally required tools (helm/kubectl for EKS) before creating resources. Disable for plan-only runs (e.g. tests) on machines without the tooling. | [./variables.tf:2](./variables.tf#L2) |
| `aws_profile` | `string` | No | AWS profile name for authentication. Set it (usually in terraform.tfvars.<workspace>) to enable AWS in a workspace; null = AWS not used, and its lazy provider is never set up. | [./variables.tf:8](./variables.tf#L8) |
| `aws_region` | `string` | No | AWS region where resources will be created | [./variables.tf:19](./variables.tf#L19) |
| `oci_profile` | `string` | No | OCI CLI config profile (~/.oci/config). Set it in terraform.tfvars.<workspace> to enable Oracle Cloud there; null (default) = OCI not used, its lazy provider is never set up. | [./variables.tf:30](./variables.tf#L30) |
| `oci_region` | `string` | No | OCI region for workspaces that use Oracle Cloud (e.g. us-ashburn-1). Null = the region in the OCI profile. | [./variables.tf:36](./variables.tf#L36) |
| `port_enabled` | `bool` | No | Enable the Port.io provider (portal backend) in a workspace. Set it in terraform.tfvars.<workspace>; false (default) = Port is never set up. | [./variables.tf:42](./variables.tf#L42) |
| `cross_account_providers` | `map(object)` | No | Cross-account AWS provider configurations. Keys: 'prod', 'infrastructure'. | [./variables.tf:48](./variables.tf#L48) |
| `owner` | `string` | No | Team or individual responsible for this infrastructure | [./variables.tf:62](./variables.tf#L62) |
| `fragments` | `list` | No |  | [./variables.tf:69](./variables.tf#L69) |
| `fragment_paths` | `list` | No |  | [./variables.tf:95](./variables.tf#L95) |
| `states` | `any` | No | Renamed to fragments. | [./variables.tf:119](./variables.tf#L119) |
| `states_paths` | `any` | No | Renamed to fragment_paths. | [./variables.tf:130](./variables.tf#L130) |
| `workspace_overrides` | `bool` | No | Whether to enable workspace-specific tfvars file overrides. Set to false in tests to ensure test variables are used directly. | [./variables.tf:141](./variables.tf#L141) |
| `aws_sso_start_url` | `string` | No | AWS SSO start URL for console link wrapping (e.g., https://d-xxxxxxxxxx.awsapps.com/start) | [./variables.tf:147](./variables.tf#L147) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `service_urls` | Service URL registry - key-to-URL mapping (null entries excluded) | [./outputs.tf:155](./outputs.tf#L155) |
| `commands` | Single operational commands by category | [./outputs.tf:165](./outputs.tf#L165) |
| `workflows` | Multi-step operational workflows by category | [./outputs.tf:174](./outputs.tf#L174) |
| `enabled_services` | List of enabled services in this deployment (includes auto-enabled and explicitly configured) | [./outputs.tf:183](./outputs.tf#L183) |
| `deployment_id` | Unique deployment identifier (namespace) for this account/region deployment | [./outputs.tf:188](./outputs.tf#L188) |
| `access_summary` | Access control summary - rule counts by module | [./outputs.tf:193](./outputs.tf#L193) |

## Module: secrets

Path: [`./secrets`](./secrets)

Cross-account secret replication. Reads secrets from authoritative source accounts and creates local copies in deployment accounts.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./secrets/variables.tf:1](./secrets/variables.tf#L1) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for resource policies | [./secrets/variables.tf:6](./secrets/variables.tf#L6) |
| `config` | `any` | No | Secret replication configuration from fragments (services.secrets) | [./secrets/variables.tf:11](./secrets/variables.tf#L11) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `replicated_secret_arns` | Map of replicated secret name to local ARN | [./secrets/outputs.tf:5](./secrets/outputs.tf#L5) |
| `replicated_parameter_arns` | Map of replicated parameter name to ARN | [./secrets/outputs.tf:10](./secrets/outputs.tf#L10) |
| `replicated_parameter_names` | Map of secret key to SSM parameter name | [./secrets/outputs.tf:15](./secrets/outputs.tf#L15) |

## Module: storage

Path: [`./storage`](./storage)

Centralized S3 bucket provisioning using dependency inversion. Modules declare their storage needs, the storage module creates and manages the resources.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `namespace` | `string` | **Yes** | Deployment namespace for resource isolation | [./storage/variables.tf:2](./storage/variables.tf#L2) |
| `aws_account_id` | `string` | **Yes** | AWS account ID for IAM policy resources | [./storage/variables.tf:7](./storage/variables.tf#L7) |
| `bucket_requests` | `list(object)` | No | Bucket definitions from other modules (storage module creates resources) | [./storage/variables.tf:18](./storage/variables.tf#L18) |
| `rds_cluster_requests` | `list(object)` | No | RDS cluster/instance requests from other modules (storage module creates resources based on type) | [./storage/variables.tf:51](./storage/variables.tf#L51) |
| `elasticache_cluster_requests` | `list(object)` | No | ElastiCache cluster requests from other modules (storage module creates resources) | [./storage/variables.tf:98](./storage/variables.tf#L98) |
| `volume_requests` | `list(object)` | No | EBS volume + attachment requests from other modules (storage owns both resources) | [./storage/variables.tf:127](./storage/variables.tf#L127) |
| `repository_requests` | `list(object)` | No | CodeCommit repository requests from other modules (storage module creates resources) | [./storage/variables.tf:154](./storage/variables.tf#L154) |
| `aws_profile` | `string` | No | AWS CLI profile for post-creation commands | [./storage/variables.tf:179](./storage/variables.tf#L179) |
| `aws_region` | `string` | No | AWS region for post-creation commands | [./storage/variables.tf:185](./storage/variables.tf#L185) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `buckets` | S3 buckets created from bucket_requests (keyed by purpose) | [./storage/outputs.tf:5](./storage/outputs.tf#L5) |
| `bucket_names` | Map of purpose => bucket name | [./storage/outputs.tf:10](./storage/outputs.tf#L10) |
| `bucket_replacement_triggers` | Map of purpose => trigger ID that changes when the bucket is recreated | [./storage/outputs.tf:15](./storage/outputs.tf#L15) |
| `bucket_arns` | Map of purpose => bucket ARN | [./storage/outputs.tf:20](./storage/outputs.tf#L20) |
| `access_logs_bucket` | Centralized access logs bucket (if any bucket requested access_logging) | [./storage/outputs.tf:25](./storage/outputs.tf#L25) |
| `config` | Storage service configuration summary | [./storage/outputs.tf:30](./storage/outputs.tf#L30) |
| `rds_clusters` | RDS Aurora clusters created from rds_cluster_requests (keyed by purpose) | [./storage/outputs.tf:35](./storage/outputs.tf#L35) |
| `rds_instances` | RDS standalone instances created from rds_instance_requests (keyed by purpose) | [./storage/outputs.tf:41](./storage/outputs.tf#L41) |
| `rds_instance_security_group_ids` | RDS instance security group IDs (map: purpose => sg_id) | [./storage/outputs.tf:47](./storage/outputs.tf#L47) |
| `elasticache_clusters` | ElastiCache clusters created from elasticache_cluster_requests (keyed by purpose) | [./storage/outputs.tf:52](./storage/outputs.tf#L52) |
| `rds_security_group_id` | RDS security group ID (for adding ingress rules) | [./storage/outputs.tf:57](./storage/outputs.tf#L57) |
| `elasticache_security_group_id` | ElastiCache security group ID (for adding ingress rules) | [./storage/outputs.tf:62](./storage/outputs.tf#L62) |
| `repositories` | CodeCommit repositories created from repository_requests (keyed by purpose) | [./storage/outputs.tf:67](./storage/outputs.tf#L67) |
| `commands` | Portal self-service action commands from the storage module | [./storage/outputs.tf:72](./storage/outputs.tf#L72) |
| `inventory` | Non-sensitive storage resource summary for portal catalog (keyed by purpose) | [./storage/outputs.tf:77](./storage/outputs.tf#L77) |
| `access_security_groups` | Security groups with rules for the access module (AWS-native format) | [./storage/outputs.tf:82](./storage/outputs.tf#L82) |
| `access_resource_policies` | S3 bucket policies for the access module (AWS-native format) | [./storage/outputs.tf:87](./storage/outputs.tf#L87) |
| `volumes` | EBS volumes created from volume_requests (keyed by purpose) | [./storage/outputs.tf:92](./storage/outputs.tf#L92) |
| `repository_names` | Map of purpose => repository name | [./storage/outputs.tf:97](./storage/outputs.tf#L97) |
| `clone_urls` | Map of purpose => HTTPS clone URL | [./storage/outputs.tf:102](./storage/outputs.tf#L102) |

## Module: tenants

Path: [`./tenants`](./tenants)

Centralized tenant registry and validation.

### Fragment Structure

```yaml
services:
  tenants:
    <key>:
      entitlements: []  # list(string) - Service/class entitlements using dot-notation
```

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `config` | `map(object)` | No | Tenant entitlement declarations from matrix.tenants config | [./tenants/variables.tf:7](./tenants/variables.tf#L7) |
| `service_class_names` | `map` | No | Map of service name to class names defined in that service | [./tenants/variables.tf:18](./tenants/variables.tf#L18) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `tenants` | Full tenant registry (all tenants) | [./tenants/outputs.tf:4](./tenants/outputs.tf#L4) |
| `active_tenants` | Active tenants only | [./tenants/outputs.tf:9](./tenants/outputs.tf#L9) |
| `active_tenant_codes` | List of active tenant codes (for validation in consumer modules) | [./tenants/outputs.tf:14](./tenants/outputs.tf#L14) |
| `tenant_count` | Statistics about tenant registry | [./tenants/outputs.tf:19](./tenants/outputs.tf#L19) |
| `tenants_by_service` | Map of service name to entitled tenant code list | [./tenants/outputs.tf:29](./tenants/outputs.tf#L29) |
| `effective_entitlements` | Resolved entitlements map (tenant code => service list) | [./tenants/outputs.tf:34](./tenants/outputs.tf#L34) |
| `tenants_by_class` | Map of class name to entitled tenant code list (resolves bare and scoped entitlements) | [./tenants/outputs.tf:39](./tenants/outputs.tf#L39) |

## Module: tests

Path: [`./tests`](./tests)

Root-level test suites and the module test runner.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `run_all_module_tests` | `bool` | No | When enabled, runs all module-level test suites via local-exec provisioner | [./tests/variables.tf:1](./tests/variables.tf#L1) |

## Module: workspaces

Path: [`./workspaces`](./workspaces)

Enables workspace-specific variable overrides using `terraform.tfvars.{workspace}` files.

### Arguments

This module supports the following arguments:

| Variable | Type | Required | Description | Ref |
|----------|------|----------|-------------|-----|
| `default_aws_profile` | `string` | No | Default AWS profile from base terraform.tfvars (null = AWS not configured) | [./workspaces/variables.tf:1](./workspaces/variables.tf#L1) |
| `default_aws_region` | `string` | **Yes** | Default AWS region from base terraform.tfvars (used when workspace file doesn't exist or doesn't override) | [./workspaces/variables.tf:7](./workspaces/variables.tf#L7) |
| `default_oci_profile` | `string` | No | Default OCI profile from base terraform.tfvars (null = OCI not used) | [./workspaces/variables.tf:12](./workspaces/variables.tf#L12) |
| `default_oci_region` | `string` | No | Default OCI region from base terraform.tfvars (null = region from the OCI profile) | [./workspaces/variables.tf:18](./workspaces/variables.tf#L18) |
| `default_port_enabled` | `bool` | No | Default for wiring in the Port provider, from base terraform.tfvars | [./workspaces/variables.tf:24](./workspaces/variables.tf#L24) |
| `default_fragments` | `list` | **Yes** | Default fragments list from base terraform.tfvars (used when workspace file doesn't exist or doesn't override) | [./workspaces/variables.tf:30](./workspaces/variables.tf#L30) |
| `default_fragment_paths` | `list` | No | Default extra fragment search paths from base terraform.tfvars (used when workspace file doesn't exist or doesn't override) | [./workspaces/variables.tf:35](./workspaces/variables.tf#L35) |
| `default_owner` | `string` | **Yes** | Default owner from base terraform.tfvars (used when workspace file doesn't exist or doesn't override) | [./workspaces/variables.tf:41](./workspaces/variables.tf#L41) |
| `workspace_file_path` | `string` | No | Override the workspace file to parse (default: terraform.tfvars.<workspace> in the root). Used by tests to point at fixtures. | [./workspaces/variables.tf:46](./workspaces/variables.tf#L46) |
| `enabled` | `bool` | No | Whether to resolve workspace-specific overrides from tfvars files. When false, always returns defaults (useful for tests). | [./workspaces/variables.tf:52](./workspaces/variables.tf#L52) |

### Attributes

This module exports the following attributes:

| Output | Description | Ref |
|--------|-------------|-----|
| `aws_profile` | Resolved AWS profile for current workspace (from workspace file or default) | [./workspaces/outputs.tf:1](./workspaces/outputs.tf#L1) |
| `aws_region` | Resolved AWS region for current workspace (from workspace file or default) | [./workspaces/outputs.tf:6](./workspaces/outputs.tf#L6) |
| `oci_profile` | Resolved OCI profile for current workspace (null = OCI not used) | [./workspaces/outputs.tf:11](./workspaces/outputs.tf#L11) |
| `oci_region` | Resolved OCI region for current workspace (null = region from the OCI profile) | [./workspaces/outputs.tf:16](./workspaces/outputs.tf#L16) |
| `optional_providers` | Optional providers this workspace declares (beyond the always-on set), e.g. [\ | [./workspaces/outputs.tf:21](./workspaces/outputs.tf#L21) |
| `owner` | Resolved owner for current workspace (from workspace file or default) | [./workspaces/outputs.tf:26](./workspaces/outputs.tf#L26) |
| `fragments` | Resolved fragments list for current workspace (from workspace file or default) | [./workspaces/outputs.tf:31](./workspaces/outputs.tf#L31) |
| `fragment_paths` | Resolved extra fragment search paths for current workspace, as written (from workspace file or default) | [./workspaces/outputs.tf:43](./workspaces/outputs.tf#L43) |
| `workspace` | Current Terraform workspace name | [./workspaces/outputs.tf:48](./workspaces/outputs.tf#L48) |
| `is_default_workspace` | Whether currently using the default workspace (true = using base terraform.tfvars only) | [./workspaces/outputs.tf:53](./workspaces/outputs.tf#L53) |
| `workspace_file_path` | Path to workspace-specific tfvars file (may not exist) | [./workspaces/outputs.tf:58](./workspaces/outputs.tf#L58) |
| `workspace_file_exists` | Whether workspace-specific tfvars file exists | [./workspaces/outputs.tf:63](./workspaces/outputs.tf#L63) |
