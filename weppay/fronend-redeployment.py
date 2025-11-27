import paramiko
import getpass
import sys

# -----------------------------
# CONFIGURE THESE
# -----------------------------
EC2_HOST = "13.203.84.183"
EC2_USER = "ubuntu"    # or root
KEY_PATH = ""          # leave blank to use password login

# -----------------------------
# PASS ARGUMENTS
# -----------------------------
# python deploy.py admin gituser gitpat
if len(sys.argv) != 4:
    print("Usage: python deploy.py <admin|client|both> <git_username> <git_password_or_pat>")
    sys.exit(1)

DEPLOY_TARGET = sys.argv[1]           # admin/client/both
GIT_USERNAME = sys.argv[2]
GIT_PASSWORD = sys.argv[3]
# password = sys.argv[4]            # PAT or password

def ssh_deploy():
    print("Connecting to EC2...")

    ssh = paramiko.SSHClient()
    ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())

    # -------------------------------------
    # AUTH METHOD - KEY OR PASSWORD
    # -------------------------------------
    if KEY_PATH.strip():
        print("Using SSH key authentication...")
        key = paramiko.RSAKey.from_private_key_file(KEY_PATH)

        ssh.connect(
            hostname=EC2_HOST,
            username=EC2_USER,
            pkey=key
        )
    else:
        print("Using SSH password authentication...")
        password = getpass.getpass("Enter SSH Password: ")

        ssh.connect(
            hostname=EC2_HOST,
            username=EC2_USER,
            password=password
        )

    print("Connected!")

    # -------------------------------------
    # REMOTE COMMAND WITH PARAMETERS
    # -------------------------------------
    REMOTE_COMMAND = f"sudo /home/weppay/deploy_frontend.sh {DEPLOY_TARGET} {GIT_USERNAME} {GIT_PASSWORD}"

    print(f"Running remote deployment: {REMOTE_COMMAND}\n")

    stdin, stdout, stderr = ssh.exec_command(REMOTE_COMMAND)

    # Live output
    for line in iter(stdout.readline, ""):
        print(line, end="")

    # Errors
    err = stderr.read().decode()
    if err.strip():
        print("\nERRORS:")
        print(err)

    ssh.close()
    print("\nDeployment Finished.")


if __name__ == "__main__":
    ssh_deploy()
