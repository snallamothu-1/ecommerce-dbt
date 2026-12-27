# Start a work session with:  source ~/ecommerce_dbt/start.sh
cd ~/ecommerce_dbt
source .venv/bin/activate

# Load the account and user from .env and pass them on to dbt
set -a
source ./.env
set +a

# Use the key passphrase saved in the macOS Keychain, or ask for it if there is none.
# To save it once:  security add-generic-password -U -a "$USER" -s ecommerce_dbt_key -w
DBT_ENV_SECRET_KEY_PASSPHRASE="$(security find-generic-password -a "$USER" -s ecommerce_dbt_key -w 2>/dev/null)"
if [ -z "$DBT_ENV_SECRET_KEY_PASSPHRASE" ]; then
  printf "Key passphrase: "
  read -rs DBT_ENV_SECRET_KEY_PASSPHRASE
  echo
fi
export DBT_ENV_SECRET_KEY_PASSPHRASE
echo "Ready. Try: dbt debug"
