"""
CityPulse Mobility Analytics
Environment Variable Credential Management

Google Secret Manager activation was restricted
because the project had no active billing account.

This script demonstrates an alternative approach
without hardcoding or printing credentials.
"""

import os

secret = os.getenv("CITYPULSE_API_KEY")

if secret:
    print("SUCCESS: Credential retrieved")
    print("Secret configured: YES")
    print("Secret value printed: NO")
    print("Credential source: Environment Variable")
else:
    print("ERROR: Credential not found")
    raise SystemExit(1)
