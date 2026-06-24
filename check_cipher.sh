#!/bin/bash

HOST="localhost"
PORT="8000"
CIPHER="ECDHE-RSA-CHACHA20-POLY1305"

echo "=========================================="
echo "Checking cipher suite availability:"
echo "$CIPHER"
echo "=========================================="
echo ""

# Test connection with specific cipher
echo "Attempting connection to $HOST:$PORT..."
RESULT=$(echo "Q" | timeout 5 openssl s_client -connect $HOST:$PORT -cipher $CIPHER -tls1_2 2>&1)

# Check if connection succeeded
if echo "$RESULT" | grep -q "Cipher is $CIPHER"; then
    echo "✅ SUCCESS - Cipher $CIPHER is available!"
    echo ""
    echo "Connection details:"
    echo "$RESULT" | grep -E "Protocol|Cipher|Server|Verify"
    exit 0
elif echo "$RESULT" | grep -q "no ciphers available"; then
    echo "❌ ERROR - Cipher $CIPHER is NOT available"
    echo "Server does not support this cipher"
    exit 1
elif echo "$RESULT" | grep -q "Connection refused"; then
    echo "❌ ERROR - Cannot connect to $HOST:$PORT"
    echo "Server is not responding"
    exit 2
else
    echo "⚠️  WARNING - Unexpected result"
    echo "Full output:"
    echo "$RESULT"
    exit 3
fi
