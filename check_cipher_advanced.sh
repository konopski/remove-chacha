#!/bin/bash

# Default values
HOST="${1:-localhost}"
PORT="${2:-8000}"
CIPHER="${3:-ECDHE-RSA-CHACHA20-POLY1305}"
TLS_VERSION="${4:-tls1_2}"

echo "=========================================="
echo "Checking cipher suite availability"
echo "=========================================="
echo "Host:        $HOST"
echo "Port:        $PORT"
echo "Cipher:      $CIPHER"
echo "TLS Version: $TLS_VERSION"
echo "=========================================="
echo ""

# Function to test cipher suite
test_cipher() {
    local host=$1
    local port=$2
    local cipher=$3
    local tls_ver=$4

    echo "Attempting connection..."
    RESULT=$(echo "Q" | timeout 5 openssl s_client -connect $host:$port -cipher $cipher -$tls_ver 2>&1)

    # Check result
    if echo "$RESULT" | grep -q "Cipher is $cipher"; then
        echo ""
        echo "✅ SUCCESS - Cipher $cipher is available!"
        echo ""
        echo "╔══════════════════════════════════════╗"
        echo "║      Connection Details              ║"
        echo "╚══════════════════════════════════════╝"

        # Extract key information
        PROTOCOL=$(echo "$RESULT" | grep "Protocol" | awk '{print $3}')
        CIPHER_USED=$(echo "$RESULT" | grep "Cipher" | grep -v "Cipher Suite" | head -1 | awk -F': ' '{print $2}')
        KEY_SIZE=$(echo "$RESULT" | grep "Server public key is" | awk '{print $5" "$6}')
        TEMP_KEY=$(echo "$RESULT" | grep "Server Temp Key:" | awk -F': ' '{print $2}')

        echo "📋 Protocol:      $PROTOCOL"
        echo "🔐 Cipher:        $CIPHER_USED"
        echo "🔑 Key Size:      $KEY_SIZE"
        echo "⚡ Temp Key:      $TEMP_KEY"
        echo ""

        # Check Perfect Forward Secrecy
        if echo "$cipher" | grep -qE "ECDHE|DHE"; then
            echo "✅ Perfect Forward Secrecy (PFS): YES"
        else
            echo "⚠️  Perfect Forward Secrecy (PFS): NO"
        fi

        return 0
    elif echo "$RESULT" | grep -q "no ciphers available"; then
        echo ""
        echo "❌ ERROR - Cipher $cipher is NOT available"
        echo "Server does not support this cipher for $tls_ver"
        return 1
    elif echo "$RESULT" | grep -q "Connection refused\|connect: Connection refused"; then
        echo ""
        echo "❌ ERROR - Cannot connect to $host:$port"
        echo "Server is not responding or port is closed"
        return 2
    else
        echo ""
        echo "⚠️  WARNING - Unexpected result"
        echo ""
        echo "Debug output:"
        echo "$RESULT" | head -20
        return 3
    fi
}

# Run test
test_cipher "$HOST" "$PORT" "$CIPHER" "$TLS_VERSION"
EXIT_CODE=$?

echo ""
echo "=========================================="
echo "Exit code: $EXIT_CODE"
echo "=========================================="

exit $EXIT_CODE
