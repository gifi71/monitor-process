# Monitor Process Script

A lightweight **Bash script** with `systemd` integration for monitoring a Linux process and reporting its status to a remote endpoint.

This project was originally created as part of the **Effective Mobile - Junior DevOps test task**.

---

## Features

* Monitors a given process (`test` by default).
* Detects process restarts and logs them.
* Sends an HTTPS request to a monitoring endpoint if the process is running.
* Logs errors if the monitoring server is unavailable.
* Runs automatically every minute via a `systemd` timer.
* Supports log rotation via `logrotate`.

---

## Design Decisions

1. **systemd timer instead of cron**

   * Native integration with `systemd`.
   * Better observability with `journalctl`.
   * More flexible and reliable scheduling than `cron`.

2. **`/var/run` for state tracking**

   * Stores the last known PID to detect restarts.
   * Lightweight, no need for databases or external storage.

3. **Plain text logging to `/var/log/monitoring.log`**

   * Standard Linux logging pattern.
   * Easily integrated with log rotation.

---

## Requirements

* Linux system with `systemd`.
* `bash`, `curl`, `pgrep`.
* `logrotate` (for log rotation).

---

## Installation

1. Clone the repository and move into the project folder:

   ```bash
   git clone https://github.com/gifi71/monitor-process.git
   cd monitor-process
   ```

2. Copy the script to `/usr/local/bin`:

   ```bash
   sudo cp monitor-process.sh /usr/local/bin/
   sudo chmod +x /usr/local/bin/monitor-process.sh
   ```

3. Copy or symlink the `systemd` service file:

   ```bash
   sudo cp monitor-process.service /etc/systemd/system/
   # or
   sudo ln -s $(pwd)/monitor-process.service /etc/systemd/system/
   ```

4. Copy or symlink the `systemd` timer file:

   ```bash
   sudo cp monitor-process.timer /etc/systemd/system/
   # or
   sudo ln -s $(pwd)/monitor-process.timer /etc/systemd/system/
   ```

5. Reload `systemd` and enable the timer:

   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now monitor-process.timer
   ```

---

## Usage

* Logs are written to:

  ```plain
  /var/log/monitoring.log
  ```

* Check timer status:

  ```bash
  systemctl status monitor-process.timer
  ```

* Check last runs:

  ```bash
  journalctl -u monitor-process.service
  ```

---

## Log Rotation Setup

Create a config for `logrotate`:

`/etc/logrotate.d/monitor-process`

```conf
/var/log/monitoring.log {
    daily
    rotate 7
    compress
    missingok
    notifempty
    create 0640 root root
    postrotate
        systemctl kill -s HUP monitor-process.service >/dev/null 2>&1 || true
    endscript
}
```

* Logs will rotate **daily**.
* Keeps **7 days of history**.
* Old logs are compressed automatically.

Trigger rotation manually:

```bash
sudo logrotate -f /etc/logrotate.d/monitor-process
```
