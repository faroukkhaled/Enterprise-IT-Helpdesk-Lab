# Scenario 06 - "The printer isn't printing"

**Ticket:** NG-1006 - Dina Khalil (Sales, `dkhalil`), CLIENT01. Sales queue stuck, nothing prints. Priority P3.

## Diagnosis
Print queue on DC01 (`\\DC01\Sales-Printer`) showed 14 jobs, the oldest in Error state blocking the rest. Print Spooler on the client was fine; the server queue was wedged.

## Resolution
```powershell
# on DC01
Get-PrintJob -PrinterName "Sales-Printer" | Where-Object JobStatus -match 'Error' | Remove-PrintJob
Restart-Service Spooler
Get-PrintJob -PrinterName "Sales-Printer"     # queue drains
```
Test page from CLIENT01 prints. Checked the failed job: a corrupted PDF from an external email attachment.

## Closure note
Cleared one errored job blocking the queue, restarted the spooler, queue drained. Documented the queue-clear procedure in the ticket for the next agent. Told Sales to re-send the original PDF by another channel if it fails again.
