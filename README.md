
# Corporate Partner Onboarding & Offboarding Script

This script allows you to onboard or offboard corporate partners by making API requests to InStride's corporate platform for tickets like this [one](https://instride.atlassian.net/browse/SRE-8643). The script retrieves necessary parameters from CloudTruth and requests a bearer token for authentication. Depending on the selected operation (onboarding or offboarding), it sends a `PATCH` request to update tenant statuses.

## Features

- **Onboarding**: Marks a corporate partner as "opted in" with a paid subscription.
- **Offboarding**: Marks a corporate partner as "not started" with a subscription set to unpaid.
- **Bearer Token**: Automatically retrieves an OAuth bearer token for authentication.
- **CloudTruth Integration**: Retrieves API credentials (client ID, secret, and audience) from CloudTruth.
- **Operation Selector**: Uses an interactive prompt to select between onboarding and offboarding.

## Prerequisites

Before running the script, ensure you have the following:

### 1. Python 3.9+ installed
Make sure Python is installed and accessible from your terminal. You can check the version with:
```bash
python --version
```

### 2. `pip` and `virtualenv`
Make sure `pip` is installed. If not, install it:
```bash
sudo apt install python3-pip  # Linux
brew install python  # macOS
```

To create a clean environment, install `virtualenv`:
```bash
pip install virtualenv
```

### 3. Create and activate a virtual environment
Create a virtual environment for your project:
```bash
virtualenv venv
```

Activate the virtual environment:
```bash
# On macOS/Linux:
source venv/bin/activate

# On Windows:
venv\Scripts\activate
```

### 4. CloudTruth CLI installed
Make sure the CloudTruth CLI is installed and authenticated with your organization.
You can install the CloudTruth CLI from the official site: [CloudTruth CLI Installation](https://docs.cloudtruth.com/cli/install).

### 5. `curl` installed
This script uses the `curl` command to test API requests. Make sure it is installed on your system:
```bash
# macOS/Linux:
brew install curl

# On Windows:
winget install curl
```

## Installation

1. **Clone the repository or download the script:**
```bash
git clone https://github.com/yourusername/corporate-onboarding-offboarding.git
cd corporate-onboarding-offboarding
```

2. **Install the required dependencies:**
Run the following command inside your virtual environment to install all dependencies:
```bash
pip install -r requirements.txt
```

### Requirements

- **requests**: For making HTTP requests.
- **inquirer**: For interactive command-line prompts.
- **colorama**: For colorized output in the terminal.

The script uses the following Python libraries:
```bash
requests==2.28.1
inquirer==2.10.1
colorama==0.4.6
```

## Usage

1. **Activate your virtual environment** if you haven't already:
```bash
# On macOS/Linux:
source venv/bin/activate

# On Windows:
venv\Scripts\activate
```

2. **Run the script** by executing the following command:
```bash
python onboard_offboard.py
```

### Script Walkthrough

- **Step 1:** Select the operation type (Onboard or Offboard) using an interactive prompt.
- **Step 2:** Enter the `corporatePartnerId` when prompted. This is required to identify the partner you want to update.
- **Step 3:** The script will retrieve the necessary credentials (client ID, secret, audience) from CloudTruth.
- **Step 4:** It will request an OAuth bearer token for authentication.
- **Step 5:** Depending on the operation, it will either onboard or offboard the corporate partner and display the result.

### Example:

**Onboarding a corporate partner:**
```bash
python onboard_offboard.py
```

**Script output:**
```bash
[?] Select the operation you want to perform: Onboard
Enter the corporatePartnerId: d16b215f-e433-4cbc-aaf7-2475bf526f21
Requesting bearer token...
Bearer token retrieved successfully.
Successfully sent Onboard request for corporatePartnerId: d16b215f-e433-4cbc-aaf7-2475bf526f21
Response content:
{
  "corporatePartnerId": "d16b215f-e433-4cbc-aaf7-2475bf526f21",
  "updateTenantStatusesDto": {
    "subscriptionPaidStatus": true,
    "optInStatus": "OPTED_IN"
  },
  "result": {
    "acknowledged": true,
    "modifiedCount": 1,
    "upsertedId": null,
    "upsertedCount": 0,
    "matchedCount": 1
  }
}
```

## Environment Setup

The script automatically retrieves parameters from CloudTruth for the following projects and keys:
- **MS: CorporatePartner**
  - `audience`
  - `client_id`
- **Secrets: CorporatePartner**
  - `client_secret`

Make sure your CloudTruth account has access to these parameters, and they are correctly set up in the production environment.

## Error Handling

- If the script cannot retrieve the bearer token or encounters issues with the API call, an error message will be displayed.
- Any failed operations will be logged in the console.

## License

Property of InStride.

## Contributing

Feel free to open issues or submit pull requests to improve this script. All contributions are welcome!

---
# ld
