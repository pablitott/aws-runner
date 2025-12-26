
# AWS Environment Configuration Help

As a developer, your AWS credentials and configuration are typically stored in `~/.aws/credentials` and `~/.aws/config` on your local machine. When working on a remote system (such as a CI/CD runner or EC2 instance), you often need to provide AWS environment variables for authentication and automation.

## Workflow

1. **Extract AWS Credentials to Environment Variables (Local):**
	- Use the `aws_init.sh` script to export your AWS credentials and config as environment variables from your local `~/.aws/credentials` and `~/.aws/config` files.
	- This makes your AWS keys available to any process or script that needs them.

2. **Set AWS Environment Variables on Remote System:**
	- Transfer the exported environment variables to your remote environment (e.g., via CI/CD Variables, SSH, or environment files).

3. **Configure AWS CLI on Remote (Optional):**
	- On the remote system, use the `aws_configure.sh` script to save the environment variables back into AWS CLI credential files if needed.
	- This allows AWS CLI and SDKs to use the credentials as if they were in `~/.aws/credentials` and `~/.aws/config`.

## Example Usage

**On your local machine:**
```bash
source aws_init.sh
# Now your AWS environment variables are set
```

**On the remote system:**
```bash
source aws_configure.sh
# This writes the environment variables to ~/.aws/credentials and ~/.aws/config
```

## Notes
- Always keep your AWS credentials secure. Never commit them to version control.
- Use IAM roles and temporary credentials where possible for better security.

