#!/bin/sh
#
# Everything EAS needs in order to talk to Apple, in exactly one place.
#
# It used to be four copies of the same three environment variables, one per
# `ship:` script, and the copies had drifted: none of them carried
# EXPO_APPLE_TEAM_ID. Without it eas-cli cannot use the App Store Connect key at
# all, so it never authenticates with Apple — and it does not say so. It says
#
#   All credentials are ready to build
#
# and hands the build whichever provisioning profile it saw last, however old
# and whatever it is missing. The build then fails in Xcode, complaining about
# entitlements that are plainly there, and nothing anywhere mentions the
# variable that was missing. That cost an afternoon.
#
# Usage: scripts/ship.sh build --platform ios --profile beta …
#        scripts/ship.sh device:create
#
set -eu

# The key file is optional. A submit uses the App Store Connect key stored in
# EAS. Only Apple sign-in during a build (to make or check a provisioning
# profile, or to register a device) needs the file: set EXPO_ASC_API_KEY_PATH to
# it for that run. CI does this from its secret.
export EXPO_APPLE_TEAM_ID="${EXPO_APPLE_TEAM_ID:-Q6S85K68D5}"

if [ -n "${EXPO_ASC_API_KEY_PATH:-}" ]; then
  if [ ! -f "$EXPO_ASC_API_KEY_PATH" ]; then
    echo "No App Store Connect key at $EXPO_ASC_API_KEY_PATH" >&2
    exit 1
  fi
  export EXPO_ASC_API_KEY_PATH
  export EXPO_ASC_KEY_ID="${EXPO_ASC_KEY_ID:-63597Q5V4W}"
  export EXPO_ASC_ISSUER_ID="${EXPO_ASC_ISSUER_ID:-832c7a95-015d-4194-8b8f-06a971830915}"
else
  echo "Note: EXPO_ASC_API_KEY_PATH is not set. The build uses the provisioning" >&2
  echo "profile stored in EAS and does not check it with Apple." >&2
fi

# The local eas-cli, not whatever is installed globally. See eas.json's
# cli.version, which refuses anything older than the version that works.
exec ./node_modules/.bin/eas "$@"
