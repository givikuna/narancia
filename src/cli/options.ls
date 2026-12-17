export const VERSION = '0.0.0.8'
export const CONFIG_FILE = '.narancia.json'

export const DEFAULTS =
    * dir: '.'
      file: off
      output-file: 'narancia.txt'
      git: off
      includeGit: off
      override: off
      ignore-folders: []
      ignore-files: []
      ignore: []
      max-depth: null
      dirs-first: off
      show-hidden: on
      root-name: null
      from-json: null
      to-json: off

export const HELP_TXT = (.join('\n')) [
    'narancia - File tree generator',
    '',
    'Usage:',
    '  narancia [options] [dir]',
    '',
    'Options:',
    '  -f, --file[=<path>]     Write output to narancia.txt (or <path>)',
    '      --output <path>     Write output to <path> (implies --file)',
    '  -g, --git               Only include files tracked by git (excludes .git)',
    '      --include-git       Include the .git directory',
    '  -o, --override          Ignore .narancia.json and use CLI options only',
    '  -j, --from-json <path>  Render a tree from a JSON file (use "-" for stdin)',
    '      --to-json           Output the generated tree as JSON',
    '      --ignore-dir <pat>  Ignore matching folder (repeatable)',
    '      --ignore-file <pat> Ignore matching file (repeatable)',
    '      --ignore <pat>      Ignore matching file or folder (repeatable)',
    '  -d, --max-depth <n>     Maximum directory depth to traverse',
    '      --dirs-first        List directories before files',
    '      --no-dirs-first     Sort directories and files together',
    '      --no-hidden         Exclude dotfiles and dotfolders',
    '      --root-name <name>  Override the displayed root name',
    '  -v, --version           Show version',
    '  -h, --help              Show this help message',
    '',
    ]
