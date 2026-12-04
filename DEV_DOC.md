<!--toc:start-->
- [Developer Documentation](#developer-documentation)
  - [Prerequisites](#prerequisites)
  - [Project Structure](#project-structure)
- [Environment Setup](#environment-setup)
  - [Cloning the Repository](#cloning-the-repository)
  - [Configuring Secrets](#configuring-secrets)
  - [Configuring Environment Variables](#configuring-environment-variables)
  - [Preparing Data Directories](#preparing-data-directories)
  - [Building and Launching the Project](#building-and-launching-the-project)
- [Managing Containers](#managing-containers)
  - [Useful Development Commands](#useful-development-commands)
  - [data deletion](#data-deletion)
<!--toc:end-->

# Developer Documentation

## Prerequisites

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

Make sure the Docker daemon is running before launching the project.

## Project Structure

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
    ├── docker-compose.yml
    └── requirements/
        ├── mariadb/
        ├── nginx/
        ├── wordpress/
        └── bonus/
            ├── adminer/
            ├── bluemap/
            ├── pure-ftpd/
            ├── redis/
            └── static-site/
```

Each service has its own directory containing its Dockerfile and, when necessary, an entrypoint script and configuration files.

The `docker-compose.yml` file defines the services, their networks, volumes, dependencies and configuration.

# Environment Setup

## Cloning the Repository

Clone the repository and enter its root directory:
git clone <repository-url>
cd <repository-directory>
All Makefile commands should be executed from the root of the repository.

## Configuring Environment Variables

The project uses a `.env` file to define environment variables consumed by Docker Compose.

A template file named `.env.example` is provided in the `srcs/` directory.

Before launching the project, create your own `.env` file by copying the template:

```bash
cp srcs/.env.example srcs/.env
```

Open `srcs/.env` and customise the variables according to your environment.

Make sure to review and configure all required values, such as:

- **Domain name:** The domain used to access the website.
- **Ports:** The ports exposed by the services, if configurable.
- **Data paths:** The host directories used to store persistent data.
- **Other service configuration:** Any additional environment variables required by the Docker Compose configuration.

Refer to the comments in `.env.example` to understand the purpose of each variable.

**Important:** Do not modify `.env.example` directly. Keep it as a reference template for other developers. The actual configuration should be stored in `.env`.

Do not commit `.env` if it contains sensitive information.

## Configuring Secrets

The project uses Docker secrets to handle sensitive information such as database and WordPress passwords.

The `secrets/` directory contains the following files:

| File | Purpose |
| --- | --- |
| `db_admin_password.txt` | MariaDB administrator password. |
| `db_user_password.txt` | Regular MariaDB user password. |
| `db_wp_password.txt` | WordPress database user password. |
| `wp_admin_password.txt` | WordPress administrator password. |
| `wp_user_password.txt` | Regular WordPress user password. |
| `ftp_password.txt` | FTP account password. |

To generate the initial secret files, run:

```bash
make secrets
make create_databases
```

**Important:** The `secrets` target creates template passwords. These are placeholders and must be replaced with actual passwords before launching the project.

Open the files inside `secrets/` and replace their contents with secure passwords.

The Makefile automatically applies restrictive file permissions (`600`) to the generated secret files.

Do not commit real passwords or other sensitive information to a public repository.

## Preparing Data Directories

The project stores persistent data outside the repository, under the user's home directory.

By default, the Makefile creates the following directories:

```text
~/data/
├── wordpressdatabase/
├── mariadatabase/
└── redisdatabase/
```

These directories are created automatically when executing targets that depend on `create_databases`, such as `make up`.

They are used to store persistent service data, allowing it to survive container recreation.

**Customizing data locations:**

The default paths can be changed by modifying the corresponding environment variables in the `.env` file,
located next to `docker-compose.yml` inside the `srcs/` directory.

This allows developers to choose different host locations for persistent data without modifying the Docker Compose configuration itself.

Make sure the directories configured in `.env` match the paths created by the Makefile's `create_databases` target.

## Building and Launching the Project

The project uses a Makefile to simplify Docker Compose operations.

To build and launch the services for the first time, execute:

```bash
make up
```

This does in order:

1. Creates the required persistent data directories.
2. Changes into the `srcs/` directory.
3. Starts the services in detached mode using Docker Compose.

# Managing Containers

The Makefile provides several shortcuts for managing the application.

| Command | Description |
| --- | --- |
| `make up` | Starts all services in detached mode. |
| `make start` | Alias for `make up`. |
| `make down` | Stops and removes the containers and Compose network. |
| `make stop` | Alias for `make down`. |
| `make re` | Stops and starts the project again. |
| `make status` | Displays the status of the containers. |
| `make log` | Displays service logs in real time. |
| `make test` | Rebuilds the images, starts the services and follows the logs. |

Docker Compose commands can also be executed directly from the `srcs/` directory.

## Useful Development Commands

Here is a summary of useful commands when developing or troubleshooting the project.

| Command | Description |
| --- | --- |
| `docker ps` | Lists running containers. |
| `docker ps -a` | Lists all containers, including stopped ones. |
| `docker images` | Lists locally available Docker images. |
| `docker volume ls` | Lists Docker volumes. |
| `docker network ls` | Lists Docker networks. |
| `docker compose config` | Validates and displays the resolved Compose configuration. |
| `docker system df` | Displays Docker disk usage. |
| `docker compose exec <service> sh` | Opens a shell inside a running container, if the image provides one. | ## Managing Volumes and Persistent Data

Persistent data is stored outside the containers so that it is not lost when containers are stopped or recreated.

By default the project uses the following host directories:

| Host directory | Purpose |
| --- | --- |
| `~/data/wordpressdatabase/` | Stores WordPress-related persistent data. |
| `~/data/mariadatabase/` | Stores MariaDB database files. |
| `~/data/redisdatabase/` | Stores Redis persistent data. |

The directories are mounted into their corresponding containers through Docker Compose volume definitions.

## data deletion

**Important:** Running `make down` does not delete persistent data. It removes the containers and Compose-managed network, while the data remains available for the next launch.

To completely reset the project and remove its persistent data:

1. **Stop the project containers:**

   ```bash
   make down
   ```

2. **Back up any important data** before proceeding.
3. **Delete the persistent data directories:**

   ```bash
   rm -rf ~/data/wordpressdatabase/
   rm -rf ~/data/mariadatabase/
   rm -rf ~/data/redisdatabase/
   ```

**Warning:** Deleting these directories permanently removes the corresponding persistent data. Make sure you have backed up anything important before proceeding.

For additional information about how to use the services and access the website, refer to `USER_DOC.md`.
