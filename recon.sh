#!/bin/bash

# Define Colors for Output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Help Menu
function display_help() {
    echo -e "${BLUE}Automated Web Reconnaissance Tool${NC}"
    echo -e "Usage: $0 -d <domain.com>"
    echo -e "Options:"
    echo -e "  -d    Target domain for reconnaissance"
    echo -e "  -h    Display this help menu"
    exit 1
}

# Parse Command Line Arguments
while getopts "d:h" opt; do
    case ${opt} in
        d ) DOMAIN=$OPTARG ;;
        h ) display_help ;;
        \? ) display_help ;;
    esac
done

if [ -z "$DOMAIN" ]; then
    echo -e "${RED}[!] Error: Target domain is required.${NC}"
    display_help
fi

# Dependency Check
dependencies=(assetfinder httprobe nmap subjack waybackurls)
echo -e "${BLUE}[*] Checking for required tools...${NC}"
for tool in "${dependencies[@]}"; do
    if ! command -v "$tool" &> /dev/null; then
        echo -e "${RED}[!] Error: $tool is not installed. Please install it to continue.${NC}"
        exit 1
    fi
done
echo -e "${GREEN}[+] All dependencies are met!${NC}"

# --- Step 1: Directory Setup ---
echo -e "${BLUE}[*] Creating structured directory layout for: $DOMAIN...${NC}"
BASE_DIR="./recon_$DOMAIN"
mkdir -p "$BASE_DIR"/{subdomains,hosts,scans,wayback/categorized}

# --- Step 2: Subdomain Enumeration ---
echo -e "${YELLOW}[*] Phase 1: Running Subdomain Enumeration via Assetfinder...${NC}"
assetfinder --subs-only "$DOMAIN" > "$BASE_DIR/subdomains/all_subs.txt"
echo -e "${GREEN}[+] Found $(wc -l < "$BASE_DIR/subdomains/all_subs.txt") unique subdomains.${NC}"

# --- Step 3: Live Host Detection ---
echo -e "${YELLOW}[*] Phase 2: Detecting Live Hosts via Httprobe...${NC}"
cat "$BASE_DIR/subdomains/all_subs.txt" | httprobe | tee "$BASE_DIR/hosts/live_hosts.txt" > /dev/null
echo -e "${GREEN}[+] $(wc -l < "$BASE_DIR/hosts/live_hosts.txt") live hosts identified.${NC}"

# Strip protocols (http:// and https://) for Nmap and Subjack processing
cat "$BASE_DIR/hosts/live_hosts.txt" | sed -e 's|^[^/]*//||' -e 's|:[0-0]*$||' | sort -u > "$BASE_DIR/hosts/stripped_hosts.txt"

# --- Step 4: Subdomain Takeover Detection ---
echo -e "${YELLOW}[*] Phase 3: Checking for Subdomain Takeovers via Subjack...${NC}"
# Note: Ensure you have a valid fingerprints.json file path configured if needed
if [ -f "fingerprints.json" ]; then
    subjack -w "$BASE_DIR/hosts/stripped_hosts.txt" -c fingerprints.json -o "$BASE_DIR/subdomains/takeover_results.txt" -ssl
else
    # Fallback without explicit fingerprint file (uses default if built-in)
    subjack -w "$BASE_DIR/hosts/stripped_hosts.txt" -o "$BASE_DIR/subdomains/takeover_results.txt" -ssl
fi
echo -e "${GREEN}[+] Subdomain takeover assessment complete. Results saved.${NC}"

# --- Step 5: Port Scanning ---
echo -e "${YELLOW}[*] Phase 4: Launching Nmap Port Scan on Live Hosts...${NC}"
# Performs a fast, reliable scan for top 100 ports with service version detection
nmap -iL "$BASE_DIR/hosts/stripped_hosts.txt" --top-ports 100 -sV -oN "$BASE_DIR/scans/nmap_scan.txt"
echo -e "${GREEN}[+] Port scanning completed successfully.${NC}"

# --- Step 6: Historical URL Analysis & Categorization ---
echo -e "${YELLOW}[*] Phase 5: Fetching and parsing Wayback Machine history...${NC}"
cat "$BASE_DIR/hosts/stripped_hosts.txt" | waybackurls > "$BASE_DIR/wayback/wayback_raw.txt"

echo -e "${BLUE}[*] Categorizing data for efficient penetration testing workflows...${NC}"
# Grep and isolate specific file structures/parameters
grep -i '\.js$' "$BASE_DIR/wayback/wayback_raw.txt" > "$BASE_DIR/wayback/categorized/js_files.txt"
grep -i '\.php$' "$BASE_DIR/wayback/wayback_raw.txt" > "$BASE_DIR/wayback/categorized/php_files.txt"
grep -i '\.json$' "$BASE_DIR/wayback/wayback_raw.txt" > "$BASE_DIR/wayback/categorized/json_files.txt"
grep -P '\?.*\=' "$BASE_DIR/wayback/wayback_raw.txt" > "$BASE_DIR/wayback/categorized/parameters.txt"

echo -e "${GREEN}[+] Categorization complete:${NC}"
echo -e "  └─ JS Files: $(wc -l < "$BASE_DIR/wayback/categorized/js_files.txt")"
echo -e "  └─ PHP Files: $(wc -l < "$BASE_DIR/wayback/categorized/php_files.txt")"
echo -e "  └─ JSON Files: $(wc -l < "$BASE_DIR/wayback/categorized/json_files.txt")"
echo -e "  └─ Parametric URLs: $(wc -l < "$BASE_DIR/wayback/categorized/parameters.txt")"

echo -e "\n${GREEN}[========== RECON COMPLETE ==========]${NC}"
echo -e "All structured data is available in: ${BLUE}$BASE_DIR/${NC}"
