*This project has been created as part of the 42 curriculum by <your-login>.*

# Inception

## Description

**Inception** is a system administration project from the 42 curriculum. Its goal is to introduce Docker and containerisation by building a small infrastructure composed of multiple services, each running in its own dedicated Docker container.

The project consists of setting up a WordPress website with NGINX as a reverse proxy and MariaDB as its database. Each service is built from its own Dockerfile rather than relying on pre-built service images.

The infrastructure is orchestrated using Docker Compose, allowing the different containers to communicate through a dedicated Docker network.

Additional services are also included as bonuses to extend the infrastructure.

### Main objectives

- Understand containerisation and Docker fundamentals.
- Build custom Docker images using Dockerfiles.
- Orchestrate multiple containers using Docker Compose.
- Configure communication between containers through Docker networks.
- Manage persistent data using Docker volumes and bind mounts.
- Handle sensitive information using Docker secrets.
- Configure services to work together within an isolated infrastructure.

### Services

The project includes the following services:

| Service | Description |
| --- | --- |
| **NGINX** | Acts as a reverse proxy, handles HTTPS connections and forwards requests to WordPress. |
| **WordPress** | Provides the website and its content management system. |
| **MariaDB** | Stores WordPress data, including users, posts and configuration. |
| **Redis** (Bonus) | Provides caching to improve WordPress performance. |
| **Adminer** (Bonus) | Provides a web-based interface for database management. |
| **Pure-FTPd** (Bonus) | Provides FTP access for file transfers. |
| **Static Site** (Bonus) | Hosts an additional static website. |
| **BlueMap** (Bonus) | Provides an interactive web-based Minecraft map visualiser. |

### Project structure

The repository is organised as follows:

```text
.
├── DEV_DOC.md
├── USER_DOC.md
├── README.md
├── Makefile
├── secrets/
│   ├── db_admin_password.txt
│   ├── db_user_password.txt
│   ├── db_wp_password.txt
│   ├── ftp_password.txt
│   ├── wp_admin_password.txt
│   └── wp_user_password.txt
└── srcs/
    ├── .env.example
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        │   ├── dockerfile
        │   └── entrypoint.sh
        ├── nginx/
        │   ├── config/
        │   ├── dockerfile
        │   └── entrypoint.sh
        ├── wordpress/
        │   ├── dockerfile
        │   └── entrypoint.sh
        └── bonus/
            ├── adminer/
            ├── bluemap/
            ├── pure-ftpd/
            ├── redis/
            └── static-site/
```

Each service has its own directory containing the files required to build and configure its Docker image.

The `docker-compose.yml` file defines the infrastructure, including services, networks, volumes, dependencies and secrets.

The `Makefile` provides shortcuts for common operations such as generating secrets, creating data directories and managing the containers.

## Instructions

### Prerequisites

Before setting up the project, make sure the following tools are installed:

| Tool | Purpose |
| --- | --- |
| **Make** | Executes the commands defined in the Makefile. |
| **Docker** | Builds and runs the containers. |
| **Docker Compose** | Manages the multi-container application and its services. |
| **Docker group** | your user must be in the docker group |

Docker Compose must be available through the `docker compose` command.

You can check that the tools are installed by running:

```bash
make --version
docker --version
docker compose version
groups
```

Make sure the Docker daemon is running before launching the project.### Installation and configuration

**1. Clone the repository**

```bash
git clone <repository-url>
cd <repository-directory>
```

**2. Configure environment variables**

Copy the provided environment template:

```bash
cp srcs/.env.example srcs/.env
```

Edit `srcs/.env` and customise the required configuration according to your environment.

Review the domain name, ports, data paths and other service-specific variables.

**3. Generate and configure secrets**

Generate the secret files using the Makefile:

```bash
make secrets
make create_databases
```

The generated files contain placeholder values. Replace them with actual secure passwords before launching the infrastructure.

**4. Build and launch the project**

To start the services:

```bash
make up
```

To rebuild the Docker images and launch the services:

```bash
make test
```

The project is now running.

For further information about accessing and managing the services, refer to `USER_DOC.md`.

### Useful commands

| Command | Description |
| --- | --- |
| `make up` | Starts the infrastructure. |
| `make down` | Stops and removes the containers. |
| `make re` | Restarts the infrastructure. |
| `make status` | Displays container status. |
| `make log` | Displays service logs in real time. |
| `make test` | Rebuilds images, starts services and follows logs. |

### Additional documentation

This repository includes two additional documentation files:

- **[USER_DOC.md](USER_DOC.md):** Explains how to use the infrastructure, access the website, manage credentials and check service status.
- **[DEV_DOC.md](DEV_DOC.md):** Explains the development environment, configuration, Docker commands, container management and persistent data.

---

### Technical comparisons

#### Virtual Machines vs Docker

| Virtual Machines | Docker |
| --- | --- |
| Each VM runs its own operating system. | Containers share the host operating system kernel. |
| Requires more system resources. | Generally lighter and more resource-efficient. |
| Usually takes longer to start. | Containers start quickly. |
| Provides hardware-level virtualisation. | Provides process isolation through containerisation. |

#### Secrets vs Environment Variables

| Secrets | Environment Variables |
| --- | --- |
| Designed to handle sensitive information. | Primarily intended for application configuration. |
| Can be provided to containers through dedicated secret files. | Values are passed through the container environment. |
| Avoids directly exposing passwords in configuration files. | Values may be visible through container inspection and process environments. |
| Requires additional configuration. | Easy to configure and use. |

#### Docker Network vs Host Network

| Docker Network | Host Network |
| --- | --- |
| Provides an isolated network for containers. | Shares the host's network namespace. |
| Containers can communicate using service names. | Containers use the host's network interfaces directly. |
| Allows better network isolation. | Provides less network isolation. |
| Port publishing can control external access. | Containers share the host's network ports. |

#### Docker Volumes vs Bind Mounts

| Docker Volumes | Bind Mounts |
| --- | --- |
| Managed by Docker. | Managed directly through host filesystem paths. |
| Stored in Docker-managed locations. | Stored at explicitly defined host locations. |
| Easier to manage independently of the host directory structure. | Allows direct access to files from the host. |
| Well suited for persistent application data. | Useful when specific host paths are required. |

The default data locations are defined under `~/data/` and can be customised through the `.env` configuration.

---

## Community Resources

The following community platforms provided additional explanations, practical examples and troubleshooting advice related to Docker:

- [Stack Overflow](https://stackoverflow.com/) — Community questions and answers about Docker configuration, containerisation and troubleshooting.
- [Reddit – Docker](https://www.reddit.com/r/docker/) — Community discussions, practical experiences and troubleshooting advice.

### Official Documentation

- [Docker Documentation](https://docs.docker.com/) — Docker fundamentals, images and containers.
- [NGINX Documentation](https://nginx.org/en/docs/) — Web server and reverse proxy configuration.
- [WordPress Documentation](https://wordpress.org/documentation/) — WordPress installation and administration.
- [MariaDB Documentation](https://mariadb.com/kb/en/documentation/) — Database configuration and management.
- [Redis Documentation](https://redis.io/docs/latest/) — Caching and Redis configuration.
- [BlueMap Documentation](https://bluemap.bluecolored.de/) — Minecraft map rendering and visualisation.
- [Pure-FTPd Documentation](https://www.pureftpd.org/project/pure-ftpd/) — FTP server configuration and management.

### AI Usage

AI tools, including ChatGPT, were used as assistance tools during the development of this project.

Their usage was mainly limited to the following tasks:

- **Documentation:** Assistance with writing, structuring and reviewing `README.md`, `USER_DOC.md` and `DEV_DOC.md`.
- **Technical explanations:** Clarification of Docker concepts, including containerisation, networking, volumes, secrets and environment variables.
- **Troubleshooting assistance:** Help understanding Docker syntax, configuration quirks and potential issues.

AI was used as a technical assistance tool, mainly to search for explanations, clarify concepts and support troubleshooting. It did not replace the understanding, implementation or verification of the project.t replace the understanding, implementation or verification of the project.
