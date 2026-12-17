# narancia

A file-tree generator.

It prints (or writes) an ASCII/Unicode tree of whatever directory you happen to be in, with various options to configure what you want to your liking.

Using a `.narancia.json` config file, you configure how `narancia` reads that directory.

## Install

Install this with flakes:

```Nix
{
    inputs.narancia.url = "github:givikuna/narancia";
}
```

And then anywhere do:

```Nix
{
    environment.systemPackages = [
        inputs.narancia.packages.${system}.narancia
    ];
}
```

## Usage

Run with

```BASH
narancia [options] [dir]
```

`dir` defaults to `.` and output goes to stdout unless `--file`/`--output` is used.

Options:

- `-f[=<path>]`, `--f[=<path>]` - Write output to `narancia.txt` or (`<path>`)
- `--output <path>` - Write output to `<path>` (implies `--file`)
- `-g`, `--git` - Only include files tracked by git, `narancia` always excludes `.git` by default (for all options, not even just this one)
- `--include-git` - Includes the `.git` directory in the tree
- `-o`, `--override` - Ignore `.narancia.json` and use `CLI` options only
- `-j`, `--from-json <path>` - Render a tree from a JSON file. Use `-` for `stdin`
- `--to-json` - Emit the generated tree as JSON instead of ASCII
- `--ignore-dir <path>` - Ignore matching folders (repeatable, glob)
- ``ignore-file <path>` - Ignore matching files (repeatable, glob)
- `--ignore <path>` - Ignore matching file or folder (repeatable, glob)
- `-d`, `--max-path <n>` - Maximum depth to traverse (`root = 0`)
- `--dirs-first` - List directories before files
- `--no-dirs-first` - Sort directories and files together
- `--no-hidden` - Exclude dotfiles/dotfolders
- `--show-hidden` - Include dotfiles (default)
- `--root-name` - Override the displayed root name
- `-v`, `--version` - Print version and exit
- `-h`, `--help` - Print help and exit

Glob patterns support `*`, `**`, `**/`, and `?`. Patterns containing `/ ` are matched against relative path.
Others match either the entry name or the relative path.

### Config File

Example:

```JSON
{
  "file": false,
  "outputFile": "narancia.txt",
  "git": false,
  "includeGit": false,
  "ignoreFolders": ["node_modules"],
  "ignoreFiles": ["*.log"],
  "ignore": [],
  "maxDepth": null,
  "dirsFirst": false,
  "showHidden": true,
  "rootName": null
}
```

## Output Format

Output format is:

```
myproject/
├── README.md
├── src/
│   ├── main.ls
│   └── cli/
│       ├── main.ls
│       └── options.ls
└── package.json
```
