<!--toc:start-->
- [Important information](#important-information)
  - [To avoid any error in the setup, refer to the readme of this repository for the first launch](#to-avoid-any-error-in-the-setup-refer-to-the-readme-of-this-repository-for-the-first-launch)
- [Services provided by the stack](#services-provided-by-the-stack)
- [Start and stop the project](#start-and-stop-the-project)
- [check services state](#check-services-state)
- [how to use and manage the website](#how-to-use-and-manage-the-website)
  - [Accessing the WordPress administration panel](#accessing-the-wordpress-administration-panel)
  - [Managing credentials](#managing-credentials)
<!--toc:end-->

# Important information

### To avoid any error in the setup, refer to the readme of this repository for the first launch

# Services provided by the stack

This project consists of a Docker-based infrastructure designed to host a WordPress website and several additional services.
Each service runs inside its own Docker container and has a specific role. Docker Compose manages the containers and their communication.
The stack includes three main services:

- **NGINX:** Handles incoming HTTPS connections and forwards requests to WordPress.
- **WordPress:** Runs the website and provides its content management interface.
- **MariaDB:** Stores the website's data, including posts, users and configuration settings.

The project also includes additional services (bonus):

- **Redis:** Provides caching to improve performance.
- **Adminer:** Allows administrators to manage the database through a web interface.
- **Pure-FTPd:** Allows file transfers to and from the server.
- **Static Site:** Hosts an additional static website.
- **BlueMap:** Provides an interactive web-based minecraft map visualizer.

# Start and stop the project

- Launch all services

```bash
#either one work
make up  
make start
```

- To stop them

```bash
#either one work
make down
make stop
```

# check services state

- **Check the current status of the services:**

  ```bash
  make status
  ```

- **For in real time detailed log**

  ```bash
  make logs
  ```

# how to use and manage the website

To connect to the wordpress server you can use either:

- localhost:{your_port}
- 127.0.0.1:{your_port} // *both are equivalent*
- Your configured domain name, if you have added a corresponding entry to /etc/hosts.

Note: The website default config uses HTTPS (and port 443 accordingly),
use https:// as prefix unless configured otherwise.

## Accessing the WordPress administration panel

To acces the WordPress administration dashboard, append /wp-admin to your website address.

For example:

- <https://localhost/wp-admin>
- <https://127.0.0.1/wp-admin>
- <https://your-domain/wp-admin>

## Managing credentials

All project credentials are stored in the `secrets/` directory at the root of the repository.

The directory contains the following files:

| File | Description |
| --- | --- |
| `db_admin_password.txt` | MariaDB root/administrator password. |
| `db_user_password.txt` | Password for a regular MariaDB user, mainly intended for database access through Adminer without using administrator privileges. |
| `db_wp_password.txt` | Password used by the WordPress database user to connect to MariaDB. |
| `ftp_password.txt` | Password for the FTP account. |
| `wp_admin_password.txt` | Password for the WordPress administrator account. |
| `wp_user_password.txt` | Password for the regular WordPress user account. |

To retrieve a password, open with your favorite text editor or use the `cat` command followed by the corresponding file path.

For example, to retrieve the WordPress administrator password:

```bash
cat secrets/wp_admin_password.txt
```

**Important:** These credentials are only used during the initialisation of the services (first launch). Changing the contents of the files afterwards will not automatically update the existing database users or WordPress accounts.

If you want to change a password after the initial setup, you have two options:

- **Reset the database:** Perform a complete database reset and initialise the services again using the updated credentials. Be aware that this will erase the existing database data.
- **Change it manually:** Connect using the current credentials and use the service's native tools or administration interface to change the password.

Make sure that any password changes are consistent across the services that depend on them (for example, WordPress database user and MariaDB wordpress user).
