# Automated Web Reconnaissance Tool

An automated, high-speed web reconnaissance tool developed in Bash. This script streamlines the initial information-gathering phase of ethical hacking and bug bounty hunting by chaining multiple open-source security utilities into a fast, unified pipeline.

## 🚀 Features

* **Subdomain Enumeration:** Passive discovery using `Assetfinder`.
* **Live Host Detection:** Filters active web endpoints using `Httprobe`.
* **Takeover Assessment:** Proactively detects dangling CNAME pointers via `Subjack`.
* **Port Scanning:** Scans active targets for the top 100 common ports with `Nmap` service version detection.
* **Historical URL Parsing:** Aggregates archived endpoints via the `Wayback Machine`.
* **Structured Workflow Output:** Automatically categorizes results into dedicated directories (`parameters`, `JS`, `PHP`, `JSON`) to facilitate efficient penetration testing workflows.

## 📁 Directory Architecture

The tool organizes data into clean, structured directories so you can immediately fuzz parameters or scrape secrets:

```text
recon_<target>/
├── hosts/
│   ├── live_hosts.txt         # Active HTTP/HTTPS endpoints
│   └── stripped_hosts.txt     # Clean syntax for Nmap/Subjack processing
├── scans/
│   └── nmap_scan.txt          # Nmap service & port scanning results
├── subdomains/
│   ├── all_subs.txt           # Total passive subdomains discovered
│   └── takeover_results.txt   # Potential subdomain takeover targets
└── wayback/
    ├── wayback_raw.txt        # Full historical URL dump
    └── categorized/
        ├── js_files.txt       # JavaScript files for endpoint/secret scraping
        ├── json_files.txt     # JSON endpoints for API analysis
        ├── parameters.txt     # URL parameters for SQLi/XSS/SSRF fuzzing
        └── php_files.txt      # Exposed PHP endpoints

```

## 🛠️ Prerequisites & Installation

Ensure you have the following open-source tools installed and available in your system `$PATH`:

* `assetfinder`
* `httprobe`
* `nmap`
* `subjack`
* `waybackurls`

### Installation Steps

1. Clone the repository:
```bash

```



git clone https://github.com/YOUR-USERNAME/Automated-Web-Recon.git
cd Automated-Web-Recon

```

2. Grant execution permissions to the script:
   ```bash
chmod +x recon.sh

```

## 📖 Usage

Run the script by passing the target domain using the `-d` flag:

```bash
./recon.sh -d target.com

```

### Options

* `-d <domain>` : Specify the target root domain.
* `-h`          : Display the help menu.

## 🛑 Disclaimer

This tool is created strictly for educational purposes, authorized penetration testing, and bug bounty programs. The author is not responsible for any misuse or damage caused by this utility. Always secure explicit, written permission before testing any target.
