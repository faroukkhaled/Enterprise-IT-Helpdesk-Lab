# 06 - Help desk / ticketing

## osTicket on SRV01 (Ubuntu 22.04)

osTicket is free and covers what this lab needs: a web intake form, email piping, queues, SLA plans and agent replies.

```bash
sudo apt update && sudo apt install -y apache2 mariadb-server php php-{mysqli,imap,xml,mbstring,gd,intl,apcu,curl} unzip
sudo mysql -e "CREATE DATABASE osticket; CREATE USER 'ost'@'localhost' IDENTIFIED BY 'lab-only-password'; GRANT ALL ON osticket.* TO 'ost'@'localhost';"
cd /var/www/html && sudo curl -L -o osTicket.zip https://github.com/osTicket/osTicket/releases/download/v1.18.2/osTicket-v1.18.2.zip
sudo unzip osTicket.zip -d . && sudo chown -R www-data:www-data upload
```

Then browse to `http://10.10.10.20/upload` and finish the web installer (database `osticket`, user `ost`).

## Queue design

| Help topic | Department owner | SLA |
|---|---|---|
| Password reset / lockout | IT Help Desk | 4 business hours |
| Access request | IT Help Desk (with manager approval) | 8 business hours |
| Network / VPN | IT Help Desk | 4 business hours |
| Hardware | IT Help Desk | Next business day |
| Software install | IT Help Desk | Next business day |
| New hire / leaver | HR -> IT | Scheduled |

## Ticket workflow

1. **Intake** - web form, email to `help@northgatelab.example`, or phone logged by the agent.
2. **Triage** - assign topic, priority and SLA; verify the requester (never reset a password for an unverified caller).
3. **Diagnose** - reproduce, isolate layer (account / device / network / app), check known issues.
4. **Resolve** - apply the fix (the scripts in `scripts/` handle the AD side and log automatically).
5. **Close with notes** - what broke, what fixed it, how to prevent it. Closure notes are the knowledge base.

## The PowerShell ticket log

The scripts in this repo (`New-HelpdeskTicket.ps1`, `Reset-UserPassword.ps1`, `Set-UserPermissions.ps1`) write a parallel machine-readable log to `scenarios/tickets/tickets-log.csv`. In a real shop osTicket is the system of record; the CSV gives the lab an auditable trail you can diff, script against and show in a portfolio without exporting a database.

Sample output: [scenarios/tickets/tickets-log.csv](../scenarios/tickets/tickets-log.csv)

Next: [07-client-machines.md](07-client-machines.md)
