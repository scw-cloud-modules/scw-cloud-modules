# Contributing to SCW Cloud Modules

Thank you for considering contributing to SCW Cloud Modules! This document provides guidelines and instructions for contributing.

## How to Contribute

### Reporting Bugs

Before creating bug reports, please check existing issues as you might find out that you don't need to create one. When you are creating a bug report, please include as many details as possible:

* **Use a clear and descriptive title**
* **Describe the exact steps to reproduce the problem**
* **Provide specific examples to demonstrate the steps**
* **Describe the behavior you observed and what behavior you expected**
* **Include Terraform version and provider version**
* **Include error messages or logs if available**

### Suggesting Features

Feature suggestions are tracked as GitHub issues. When creating a feature suggestion:

* **Use a clear and descriptive title**
* **Provide a detailed description of the suggested feature**
* **Explain why this feature would be useful**
* **List some use cases or examples**

### Pull Requests

* Fill in the required template
* Follow the Terraform style conventions
* Include tests if applicable
* Update documentation as needed
* End all files with a newline

## Development Process

### Setting Up Development Environment

1. Fork the repository
2. Clone your fork:
   ```bash
   git clone https://github.com/YOUR_USERNAME/scw-cloud-modules.git
   ```
3. Install dependencies:
   ```bash
   cd scw-cloud-modules
   ```

### Module Structure

Each module should follow this structure:

```
modules/<module-name>/
├── README.md           # Module documentation
├── main.tf             # Main resources
├── variables.tf        # Input variables
├── outputs.tf          # Output values
├── versions.tf         # Terraform and provider versions (optional)
└── examples/           # Usage examples (optional)
    └── basic/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

### Code Style

Follow [Terraform Style Conventions](https://developer.hashicorp.com/terraform/language/syntax/style):

* Use 2 spaces for indentation
* Use `snake_case` for names
* Keep lines under 100 characters
* Use comments to explain "why" not "what"

### Pre-commit Checks

Before submitting a PR, run:

```bash
# Format code
terraform fmt -recursive

# Validate configurations
terraform validate

# Run tflint (if installed)
tflint
```

### Documentation Requirements

Every module must have:

1. **README.md** with:
   - Description of what the module does
   - Usage examples
   - Input variables table
   - Output values table
   - Requirements (Terraform version, providers)
   - Related modules

2. **Inline comments** for complex logic

3. **Variable descriptions** in variables.tf

### Testing

Test your module with different scenarios:

1. **Basic usage** - Test with minimal configuration
2. **Full usage** - Test with all options enabled
3. **Destroy** - Ensure resources can be cleanly destroyed

```bash
# Initialize
terraform init

# Plan
terraform plan -out=tfplan

# Apply
terraform apply tfplan

# Destroy
terraform destroy
```

## Release Process

### Versioning

We follow [Semantic Versioning](https://semver.org/):

* **MAJOR** version for breaking changes
* **MINOR** version for new features (backward compatible)
* **PATCH** version for bug fixes (backward compatible)

### Creating a Release

1. Update version in README files
2. Update CHANGELOG.md
3. Create a git tag:
   ```bash
   git tag -a v1.0.0 -m "Release v1.0.0"
   git push origin v1.0.0
   ```
4. Create a GitHub release

## Code of Conduct

### Our Pledge

We pledge to make participation in our project a harassment-free experience for everyone.

### Expected Behavior

* Use welcoming and inclusive language
* Be respectful of differing viewpoints
* Gracefully accept constructive criticism
* Focus on what is best for the community

### Unacceptable Behavior

* Trolling, insulting comments, and personal attacks
* Public or private harassment
* Publishing others' private information without permission

## Questions?

Feel free to open an issue with the "question" label if you have any questions about contributing.

## Thank You!

Your contributions to open source, large or small, make projects like this possible. Thank you for taking the time to contribute.