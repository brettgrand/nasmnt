# nasmnt

Mount and unmount CIFS/SMB shares from a home NAS by name, without adding every
share to `/etc/fstab`.

```sh
nasmnt media photos     # mount two shares
nasmnt                  # list what is mounted
nasumnt media           # unmount one
nasmnt -U -a            # unmount everything
```

## Requirements

Linux, bash, `sudo`, and `mount.cifs` (the `cifs-utils` package on most distros).

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/brettgrand/nasmnt/v1.0.0/install.sh | sh
```

Or from a clone:

```sh
git clone https://github.com/brettgrand/nasmnt.git
cd nasmnt
./install.sh
```

This installs `nasmnt`, and a `nasumnt` symlink that unmounts, to `~/.local/bin`.
To install somewhere else, set `PREFIX`:

```sh
sudo PREFIX=/usr/local ./install.sh
```

To remove it, run `./install.sh --uninstall` with the same `PREFIX`. Your
configuration and credentials are never touched.

## Setup

1. Make a directory for each share. The directory name is the share name:

   ```sh
   mkdir -p ~/mnt/nas/media ~/mnt/nas/photos
   ```

2. Create a credentials file at `~/mnt/nas/.nascreds`, readable only by you:

   ```sh
   touch ~/mnt/nas/.nascreds
   chmod 600 ~/mnt/nas/.nascreds
   ```

   then edit it to contain:

   ```
   username=USER
   password=PASSWORD
   ```

3. Set your server in `~/.nasmnt`:

   ```sh
   NAS_SERVER=nas.example.com
   ```

## Configuration

`~/.nasmnt` is sourced by bash, so quote any values containing spaces, and only
use a file you trust. Command line options take priority over it.

| Variable     | Option | Default                                     |
|--------------|--------|---------------------------------------------|
| `NAS_SERVER` | `-s`   | `localhost`                                 |
| `NAS_PATH`   | `-p`   | `~/mnt/nas`                                 |
| `CREDS_PATH` | `-c`   | `~/mnt/nas/.nascreds`                       |
| `USERID`     | `-u`   | your user                                   |
| `GROUPID`    | `-g`   | your primary group                          |
| `MNT_OPTS`   | `-o`   | `defaults,nodev,mfsymlinks,vers=default`    |

- `CREDS_PATH` does not follow `NAS_PATH`. If you change one, check the other.
- Setting `MNT_OPTS` replaces the defaults rather than adding to them.
- The credentials path can't contain a comma, as commas separate mount options.

Run `nasmnt -h` for all the options.

## Using /etc/fstab

If a share's name differs from its directory, or it needs its own options, add an
entry to `/etc/fstab`:

```
//nas.example.com/SHARE  /home/USER/mnt/nas/DIRECTORY  cifs  noauto,iocharset=utf8  0  0
```

The server must match `NAS_SERVER` and the mount point must be under `NAS_PATH`.
Write any spaces as `\040`.

## Exit status

`0` if everything worked, including shares that were already mounted. `1` if
anything failed or was skipped; the remaining shares are still tried.

## License

[MIT](LICENSE)
