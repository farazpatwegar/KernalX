# Chroot includes

Files here are copied into the target live filesystem. Preserve ownership and modes where required and document each added configuration.

`scripts/stage-dev-manager.sh` stages the lightweight `kernelx-dev` CLI and its
optional Debian package manifests under `/usr/local`. `config/includes.chroot`
also carries `/etc/skel` desktop defaults, the branded release metadata,
LightDM settings, and artwork for the live root filesystem. These are inputs;
they do not change the build host.
