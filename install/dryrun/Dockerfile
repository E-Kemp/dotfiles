# Throwaway Ubuntu box for dry-running install/linux.sh over SSH.
# Password auth, bound to 127.0.0.1 only (see docker-compose.yml) — not
# reachable off this machine. Repo is copied in, fully isolated from the host.
FROM ubuntu:24.04

RUN apt-get update && \
    apt-get install -y --no-install-recommends openssh-server sudo git curl ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /var/run/sshd && \
    useradd -m -s /bin/bash tester && \
    echo 'tester:tester' | chpasswd && \
    echo 'tester ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers && \
    sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config

COPY --chown=tester:tester . /home/tester/dotfiles

EXPOSE 22
CMD ["/usr/sbin/sshd", "-D"]
