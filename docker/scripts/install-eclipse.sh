#!/bin/bash
# Install Eclipse Modeling Tools and required plugins
# This script reuses the native bootstrap script

set -euo pipefail

echo 'Setting up environment for Eclipse installation...'

# Export required variables for the bootstrap script
export MDE4CPP_HOME="/home/mde4cpp/git/MDE4CPP"
export MDE4CPP_ECLIPSE_TARGET_DIR="/home/mde4cpp/git/eclipse"

# Execute the native bootstrap script
bash "${MDE4CPP_HOME}/bootstrap/unix/install_eclipse.sh"
bash "${MDE4CPP_HOME}/bootstrap/unix/install_eclipse_plugins.sh"

echo '✓ Eclipse installation complete'
