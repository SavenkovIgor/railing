# DevOps best practices

## Best practices

Infrastructure as Code (IaC) manages and provisions infrastructure from code in a
repository, instead of manual configuration.

After you adopt IaC, make every change through IaC, even a small one. Then the repository tracks every change, and you can revert any of them.

Make scripts and tools idempotent: a repeated run gives the same result,
whatever the current state of the system.

Split the responsibilities:

- Provisioning creates resources: hardware, network, storage, and load balancers.
  A common tool for it is Terraform
- Configuration management installs and configures software, such as nginx, databases, and applications.
  A common tool for it is Ansible

### Difference between declarative and scripting approaches

- The declarative approach defines the desired state of the infrastructure
- The scripting approach defines the steps that reach the desired state

## Antipatterns

ClickOps runs operations tasks by clicks in a graphical interface, instead of
command-line tools or scripts.
ClickOps is slow, unreliable, and leaves no record
