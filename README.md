# lima-forward

A simplified SSH port forwarding wrapper for [Lima](https://github.com/lima-vm/lima) instances.

## Overview

Setting up SSH port forwarding to Lima instances requires remembering several boilerplate details every time:

- The SSH config file path (`~/.lima/<instance>/ssh.config`)
- The `-N` flag (no remote command)
- The `-S none` flag (disable ControlMaster)
- The hostname convention (`lima-<instance>`)

`lima-forward.sh` hides all the boilerplate and lets you focus on what matters: the port forwarding itself.

```bash
# Before
$ ssh -F ~/.lima/debian/ssh.config -N -S none -L 8080:127.0.0.1:80 lima-debian

# After
$ lima-forward.sh -L 8080:127.0.0.1:80 debian
```

## Usage

```bash
$ lima-forward.sh [ssh_options] INSTANCE_NAME
```

For detailed usage and examples:

```bash
$ lima-forward.sh --help
```

## License

This project is licensed under the [MIT License](./LICENSE).
