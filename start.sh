# Start a work session with:  source ~/ecommerce_dbt/start.sh
cd ~/ecommerce_dbt
source .venv/bin/activate

# Load the account and user from .env and pass them on to dbt
set -a
source ./.env
set +a

# Ask for the key passphrase without showing it; it lasts until this terminal closes
printf "Key passphrase: "
read -rs DBT_ENV_SECRET_KEY_PASSPHRASE
export DBT_ENV_SECRET_KEY_PASSPHRASE
echo
echo "Ready. Try: dbt debug"
