# SegOff Purple Lab

An isolated purple-team coursework lab that demonstrates an end-to-end phishing and reverse-shell attack simulation, followed by host and SIEM detection with Windows, Sysmon, Elastic Agent, Elasticsearch, and Kibana.

**Course:** Segurança Ofensiva, Master's in Cybersecurity  
**Project type:** Individual examination project  
**Approach:** Build the attack in a controlled environment, collect evidence, detect every important stage, and document practical mitigations.

> All activity in this repository was performed against disposable virtual machines in a host-only lab network. Do not use the offensive material against systems you do not own or have explicit permission to test.

## Final deliverables

The reviewed release files are indexed in [PUBLIC_RELEASE.md](PUBLIC_RELEASE.md):

- English report in PDF and DOCX formats
- Custom-design English report source
- Concise 12-slide presentation
- Detailed 54-slide presentation with code notes

## Scenario

The exercise models a realistic initial-access and detection workflow:

1. A controlled phishing campaign is prepared with GoPhish.
2. A LibreOffice Calc document demonstrates user-triggered initial access inside the lab.
3. PowerShell retrieves a staged script from the attacker VM.
4. Metasploit receives the reverse-shell session.
5. Sysmon and Windows event logs capture process and script activity.
6. Elastic Agent forwards telemetry to Elasticsearch.
7. Kibana queries and a detection rule identify the attack chain.
8. The report maps the evidence to MITRE ATT&CK and recommends mitigations.

## Lab topology

The original environment used three host-only virtual machines:

| System | Role | Main components |
|---|---|---|
| Kali Linux | Attacker simulation | GoPhish, Metasploit, msfvenom, HTTP staging |
| Windows 10 | Lab endpoint | LibreOffice, Sysmon, Elastic Agent, Microsoft Defender |
| Elastic Stack | Detection platform | Elasticsearch, Kibana, Fleet, detection rules |

The private IP addresses and sample credentials referenced in screenshots and notes belong only to these disposable lab machines.

## Repository structure

```text
segoff-purple-lab/
├── README.md
├── PUBLIC_RELEASE.md
├── LAB_JOURNAL.md
├── TROUBLESHOOTING.md
├── docs/                 # Planning, attack, detection, mitigation, and exam notes
├── artifacts/
│   ├── red/              # Controlled attack-side scripts and templates
│   └── blue/             # Detection queries and defensive rules
├── evidence/             # Screenshots and event evidence
├── images/               # Report and presentation figures
├── report/               # Final reports and presentations
└── checklists/           # Delivery and validation checklists
```

## Detection coverage

The blue-team portion focuses on evidence that remains useful even when payload names or file hashes change:

- Suspicious parent-child process relationships
- PowerShell script-block logging
- Network retrieval from an unusual process
- Persistence-related task creation
- Microsoft Defender configuration changes
- Correlated endpoint events in Kibana
- A reusable Elastic detection rule and alert evidence

## MITRE ATT&CK coverage

The documented chain includes techniques associated with phishing attachments, user execution, command and scripting interpreters, ingress tool transfer, command-and-control traffic, persistence, and impairment of defences. Exact mappings and evidence references are provided in the project documentation and final report.

## Responsible use

The offensive artifacts are included so defenders can understand and reproduce the telemetry in an isolated environment. They are not intended for deployment on public networks or third-party systems. Always obtain written authorization and use dedicated lab infrastructure.
