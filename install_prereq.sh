#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

debianInstall() {
	sudo apt-get update
	sudo apt-get install -y git iw dnsmasq rfkill hostapd screen curl build-essential python3-venv python3-dev mosquitto haveged net-tools libssl-dev iproute2 iputils-ping
}

archInstall() {
	sudo pacman -S --needed git iw dnsmasq hostapd screen curl base-devel python mosquitto haveged net-tools openssl
}

# Python packages go in a local venv, not system-wide as root. Versions are pinned
# with checksums, and sslpsk is built from the reviewed copy in vendor/.
pythonInstall() {
	python3 -m venv venv
	venv/bin/python -m pip install --require-hashes --only-binary :all: -r requirements.txt
	venv/bin/python -m pip install --no-index --no-deps --no-build-isolation ./vendor/sslpsk
}

if [[ -e /etc/os-release ]]; then
	source /etc/os-release
else
	ID=unknown
fi

case " ${ID} ${ID_LIKE-} " in
	*" debian "*) debianInstall ;;
	*" arch "*) archInstall ;;
	*) echo "Unsupported distribution: ${ID}"; exit 1 ;;
esac
pythonInstall

echo "Ready to start upgrade"
