# Rub - Directory Rule-based Backup

> [!WARNING]
> The app is still in early development stage and should not be relied upon.
> Some things might change in the future.
> Use at your own risk.

## Content

1. [About](#about)
1. [Configuration](#configuration)
   1. [Modes](#modes)
   1. [Order](#order)
   1. [Examples](#examples)
1. [Known Issues](#known-issues)
1. [Installing](#installing)
1. [Uninstalling](#uninstalling)

## About

When creating a backup for some directory, you might encounter that all the sub-directories would have different methods of creating a backup for them. Some might require additional operations such as shutting down a service. Maybe for some you want to backup just recent files, or create a backup once in a blue moon.

One of the thoughts would be to create a bash script to make a backup of the files, but sooner or later keeping track of all the scripts becomes troublesome, especially if there are a dozen of independent scripts scattered all around the system.

`Rub` provides both the ease of configuring a backup system, and keeping the flexibility of shell scripting. It reads (and executes) certain configuration files in a recursive manner. The root configuration can specify what other directories to look up for backuping before creating the current backup.

It is POSIX compliant and should work for most shells and most UNIX-like operating systems.

## Configuration

> [!CAUTION]
> The configuration files are executed when loaded.
> This might impose risks if handled improperly.
> It is also advised to keep read-only permission for the configuration files to avoid unintended tampering and unwanted code execution.

The initial configuration file should be in the same directory from where you execute the script from. All the configuration files should be called `.rul`.

Configuration files are simple shell scripts that are sourced in the process, keeping all the possibilities of shell scripting.

There are certain variables you can use as feedback to communicate what command should run to make a backup of the current folder, what will the output file be, and so on. A complete list of these variables you can see below:

| Name    | Possible values                                               | Description                                                               |
| ------- | ------------------------------------------------------------- | ------------------------------------------------------------------------- |
| allow   | \* \| a list of directories separated by sep character        | What paths to look for and make backup before making the current backup   |
| ignore  | \* \| a list of directories separated by sep character        | What paths should ignore, even if they are in allow                       |
| sep     | single character                                              | Character that separates paths for the current rule file. Defaults to ':' |
| cmd     | valid command as a string                                     | What command should be executed to make a backup of the current directory |
| out     | directory or a list of directories separated by sep character | Output backup file. Might be used in the parent rule file                 |
| mode    | sync \| async \| mixed                                        | Mode of recursive walk. Can find more about them [here](#modes)           |
| order   | a list of directories                                         | The order of recursive walk. More about them [here](#order)               |
| noinput | anything                                                      | Set to anything if the configuration won't use any child's out            |

> [!WARNING]
> If noinput isn't set, the configuration will be loaded twice.
> It can mess up certain workflow in your configuration script.

Since the config script is loaded, it can also use some set up variables from the application. Below you can find some useful ones you might want to use:

| Name         | Description                                                                      |
| ------------ | -------------------------------------------------------------------------------- |
| ins          | If noinput is not set, should be a list of children out paths separated by `sep` |
| INPUT_PATH   | Path to the current configuration file                                           |
| CONFIG_NAME  | Name of the configuration file. Should be `.rule`                                |
| VERSION      | Current version of the script                                                    |
| VERBOSE      | If the verbose flag is set, so is this                                           |
| QUIET        | If the quiet flag is set, so is this                                             |
| CONFIRM      | If the user asks for a confirmation beforehand, this variable is set             |
| DRY_RUN      | If the dry run flag is set, so is this variable                                  |
| FALLBACK_SEP | Default sep value                                                                |
| INSTALL_PATH | Default install path                                                             |

### Modes

Sometimes the order of child backup doesn't matter, and you can run them in parallel, but sometimes they can interfere and should run one after another. The `mode` variable controls exactly that.

`async`

The order of the children doesn't matter. Run them all at once and wait for them to finish the execution.

`sync`

The backup of the children will be made sequentially.

`mixed`

The order can be controlled using the `order` variable. The backup of the children is executed in async group that are executed in sync mode.

### Order

If the `mode` is set to `mixed`, this should also be set to define the order of children execution. There are groups separated by 2 `sep` (defined in the same config file or fall-backing to default) that are executed in order. The elements within a group are separated by a single `sep` and are run in parallel.

For example the following order `a:b:c::d:e::f:g`, would result in `a`, `b` and `c` sub-paths being executed in the same time. After they are done, the `d` and `e` are executed in parallel next. Later `f` is executed after `d` and `e` are done, and `g` after `f` is done.

### Examples

You can make a backup of the current directory without looking in sub-directories:

```sh
ignore=*
noinput=true
cmd="tar -czvf backup.tar.gz *"
out="backup.tar.gz"
```

Or can even set the current day for the backup file:

```sh
current_date=$(date +"%Y%m%d")
ignore=*
noinput=true
cmd="tar -czvf $current_date.tar.gz *"
out="$current_date.tar.gz"
```

Another example. Let's suppose you have a root directory with two folders: `photos` and `videos`.

```sh
# root/.rul
sep=":"
allow="photos:videos"
cmd="mv $(echo '$ins' | tr ':' ' ') ."
out="general.tar.gz"
```

```sh
# root/photos/.rul
ignore=*
noinput=true
cmd="tar -czvf photos.tar.gz *.png"
out="photos.tar.gz"
```

```sh
# root/videos/.rul
ignore=*
noinput=true
cmd="tar -czvf videos.tar.gz *.mp4"
out="videos.tar.gz"
```

## Known Issues

Feel free to submit issues if you find any.

## Prerequisites

The app is POSIX compliant, it should work on any POSIX compliant operating system. For a parallelized workflow, the tool requires [parallel](https://www.gnu.org/software/parallel/). You might want to install other assisting tools such as 7z, tar, gzip, wget.

## Installing

It's a single script that can be copied to any folder in $PATH, but it supports auto-installing.

```sh
# ./rub install
```

Or use Makefile to install it:

```sh
# make install
```

The installation feature also checks for the installed app's version and will only install the current version if it's newer than the old one. To force the installation of an older version, pass the force flag:

```sh
# ./rub install --force
```

## Uninstalling

Since it's a single script, you can just remove it from the location it's installed, but it also supports auto-uninstalling.

```sh
# rub uninstall
```

Again, can also use Makefile if it's more convenient:

```sh
# make uninstall
```
