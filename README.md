# Nginx Proxy Manager & Portainer Scripts

These scripts allow you to easily install and manage Nginx Proxy Manager and Portainer using Docker.

## Prerequisites

- Operating System: Linux (Ubuntu, Debian, CentOS, etc.)
- Permissions: Root access (sudo)

## Installation

1.  Make the scripts executable:
    ```bash
    chmod +x install.sh status.sh
    ```

2.  Run the installation script:
    ```bash
    sudo ./install.sh
    ```

3.  Follow the on-screen menu to select your desired installation:
    -   **Option 1**: Installs both Nginx Proxy Manager and Portainer.
    -   **Option 2**: Installs only Nginx Proxy Manager.
    -   **Option 3**: Installs only Portainer.

## Checking Status & Logs

To check the status of your containers and view the last 20 lines of logs, run:

```bash
sudo ./status.sh
```

## Accessing Services

-   **Nginx Proxy Manager Admin**: [http://localhost:81](http://localhost:81)
    -   Default Email: `admin@example.com`
    -   Default Password: `changeme`
-   **Portainer**: [http://localhost:9000](http://localhost:9000)

## Troubleshooting

-   If `docker-compose.yml` is missing, run `./install.sh` again to regenerate it.
-   Ensure ports 80, 81, 443, and 9000 are not occupied by other services.
