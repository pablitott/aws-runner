# How to Install a Service as a Non-Root User
[source](https://www.google.com/search?q=install+a+service+in+a+non+root+user&oq=install+a+service+in+a+non+root+user&gs_lcrp=EgZjaHJvbWUyBggAEEUYOdIBCDg1MTZqMGo3qAIIsAIB&sourceid=chrome&ie=UTF-8)
There are several approaches to install and run services as a non-root user in Linux:

## 1. User Systemd Services (Recommended)

### Create a user service unit file:
```bash
# Create the user systemd directory
mkdir -p ~/.config/systemd/user

# Create service file
cat > ~/.config/systemd/user/my-service.service << EOF
[Unit]
Description=My Service
After=network.target

[Service]
Type=simple
ExecStart=/path/to/your/application
Restart=always
RestartSec=5
Environment=XDG_RUNTIME_DIR=/run/user/%i
Environment=DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/%i/bus

[Install]
WantedBy=default.target
EOF
```

### Enable and start the service:
```bash
# Reload systemd user daemon
systemctl --user daemon-reload

# Enable service to start on boot
systemctl --user enable my-service

# Start the service
systemctl --user start my-service

# Check status
systemctl --user status my-service
```

### Enable lingering (service starts without login):
```bash
sudo loginctl enable-linger username
```

## 2. Using Supervisord

### Install supervisord:
```bash
pip install supervisor --user
```

### Create config file:
```bash
mkdir -p ~/.config/supervisord
cat > ~/.config/supervisord/supervisord.conf << EOF
[supervisord]
logfile=%(ENV_HOME)s/.config/supervisord/supervisord.log
pidfile=%(ENV_HOME)s/.config/supervisord/supervisord.pid

[program:my-service]
command=/path/to/your/application
directory=%(ENV_HOME)s
autostart=true
autorestart=true
user=%(ENV_USER)s
stdout_logfile=%(ENV_HOME)s/.config/supervisord/my-service.log
stderr_logfile=%(ENV_HOME)s/.config/supervisord/my-service.log
EOF
```

### Start supervisord:
```bash
supervisord -c ~/.config/supervisord/supervisord.conf
```

## 3. System Service with Non-Root User

### Create system service that runs as specific user:
```bash
sudo cat > /etc/systemd/system/my-service.service << EOF
[Unit]
Description=My Service
After=network.target

[Service]
Type=simple
User=username
Group=username
ExecStart=/path/to/your/application
WorkingDirectory=/home/username
Restart=always
RestartSec=5
Environment=HOME=/home/username
Environment=XDG_RUNTIME_DIR=/run/user/1001

[Install]
WantedBy=multi-user.target
EOF
```

### Enable and start:
```bash
sudo systemctl daemon-reload
sudo systemctl enable my-service
sudo systemctl start my-service
```

## 4. For GitLab Runner Specifically

### Install GitLab Runner as non-root user:
```bash
# Download GitLab Runner
sudo curl -L --output /usr/local/bin/gitlab-runner https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-linux-amd64
sudo chmod +x /usr/local/bin/gitlab-runner

# Install as service for specific user
sudo gitlab-runner install --user=automation --working-directory=/home/automation --config=/home/automation/.gitlab-runner/config.toml --service=gitlab-runner

# Start the service
sudo gitlab-runner start
```

## Key Requirements for Non-Root Services:

1. **XDG_RUNTIME_DIR**: Required for systemd user services
   ```bash
   export XDG_RUNTIME_DIR="/run/user/$(id -u)"
   ```

2. **DBUS_SESSION_BUS_ADDRESS**: For D-Bus communication
   ```bash
   export DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$(id -u)/bus"
   ```

3. **Proper permissions**: Ensure the service executable and config files are accessible by the user

4. **Lingering enabled**: For services that should start without user login
   ```bash
   sudo loginctl enable-linger username
   ```

## Best Practices:

- Use systemd user services for most applications
- Set proper environment variables
- Enable lingering for services that should start on boot
- Log to user-accessible locations
- Test service startup and restart behavior
- Use absolute paths in service definitions
