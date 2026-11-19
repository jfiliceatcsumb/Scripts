#!/bin/zsh

# Check if a file path argument ($1) was provided
if [[ -z "$1" ]]; then
    echo "Usage: $0 <path-to-pem-file>"
    exit 1
fi

INPUT_FILE="$1"

# Verify the file exists
if [[ ! -f "$INPUT_FILE" ]]; then
    echo "Error: File '$INPUT_FILE' not found."
    exit 1
fi

# Extract directory and base filename without extension for output naming
OUT_DIR=$(dirname "$INPUT_FILE")
BASE_NAME=$(basename "${INPUT_FILE%.*}")

# Split the PEM bundle into temporary individual PEM files
awk -v prefix="$OUT_DIR/${BASE_NAME}_temp_" '
    /-----BEGIN CERTIFICATE-----/ { c++; out = prefix c ".pem" }
    out != "" { print > out }
    /-----END CERTIFICATE-----/ { close(out); out = "" }
' "$INPUT_FILE"

# Enable null_glob so the loop doesn't fail if no matches are found
setopt null_glob
temp_files=("$OUT_DIR/${BASE_NAME}_temp_"*.pem)

if (( ${#temp_files} == 0 )); then
    echo "No certificates found in '$INPUT_FILE'."
    exit 1
fi

counter=1
for f in "${temp_files[@]}"; do
    # Extract the Subject line and isolate the Common Name (CN)
    raw_cn=$(openssl x509 -noout -subject -nameopt RFC2253 -in "$f" | sed -n 's/.*CN=\([^,]*\).*/\1/p')
    
    # Sanitize the CN (replace spaces, asterisks, slashes, etc. with underscores)
    safe_cn=$(echo "$raw_cn" | tr -cs '[:alnum:]._-' '_' | sed 's/^_//;s/_$//')
    
    # Fallback name if the certificate has no CN field
    if [[ -z "$safe_cn" ]]; then
        safe_cn="${BASE_NAME}_cert_${counter}"
    fi
    
    cer_file="$OUT_DIR/${safe_cn}.cer"
    
    # Prevent overwriting if two certs in the bundle share the exact same CN
    if [[ -f "$cer_file" ]]; then
        cer_file="$OUT_DIR/${safe_cn}_${counter}.cer"
    fi
    
    # Convert to binary DER .cer and clean up temp file
    openssl x509 -outform der -in "$f" -out "$cer_file"
    rm "$f"
    echo "Created: $cer_file"
    
    ((counter++))
done
