aws-login() {
  local config="${AWS_CONFIG_FILE:-$HOME/.aws/config}"

  if ! command -v aws >/dev/null 2>&1; then
    echo "aws CLI not found"
    return 1
  fi

  if [[ ! -f "$config" ]]; then
    echo "AWS config not found: $config"
    return 1
  fi

  local profiles
  profiles=("${(@f)$(awk '
    /^\[/ {
      if (profile && is_sso) print profile
      profile = ""
      is_sso = 0

      section = $0
      gsub(/^\[/, "", section)
      gsub(/\]$/, "", section)

      if (section == "default") profile = "default"
      else if (section ~ /^profile /) {
        sub(/^profile /, "", section)
        profile = section
      }
    }

    /^[[:space:]]*(sso_session|sso_start_url)[[:space:]]*=/ {
      is_sso = 1
    }

    END {
      if (profile && is_sso) print profile
    }
  ' "$config")}")

  if (( ${#profiles[@]} == 0 )); then
    echo "No AWS SSO profiles found in $config"
    return 0
  fi

  for profile in "${profiles[@]}"; do
    echo "Logging into AWS SSO profile: $profile"
    aws sso login --profile "$profile" || return $?
  done
}
