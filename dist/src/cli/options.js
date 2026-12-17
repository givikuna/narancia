(function(){
  var VERSION, CONFIG_FILE, DEFAULTS, HELP_TXT, out$ = typeof exports != 'undefined' && exports || this;
  out$.VERSION = VERSION = '0.0.0.8';
  out$.CONFIG_FILE = CONFIG_FILE = '.narancia.json';
  out$.DEFAULTS = DEFAULTS = {
    dir: '.',
    file: false,
    outputFile: 'narancia.txt',
    git: false,
    includeGit: false,
    override: false,
    ignoreFolders: [],
    ignoreFiles: [],
    ignore: [],
    maxDepth: null,
    dirsFirst: false,
    showHidden: true,
    rootName: null,
    fromJson: null,
    toJson: false
  };
  out$.HELP_TXT = HELP_TXT = function(it){
    return it.join('\n');
  }(['narancia - File tree generator', '', 'Usage:', '  narancia [options] [dir]', '', 'Options:', '  -f, --file[=<path>]     Write output to narancia.txt (or <path>)', '      --output <path>     Write output to <path> (implies --file)', '  -g, --git               Only include files tracked by git (excludes .git)', '      --include-git       Include the .git directory', '  -o, --override          Ignore .narancia.json and use CLI options only', '  -j, --from-json <path>  Render a tree from a JSON file (use "-" for stdin)', '      --to-json           Output the generated tree as JSON', '      --ignore-dir <pat>  Ignore matching folder (repeatable)', '      --ignore-file <pat> Ignore matching file (repeatable)', '      --ignore <pat>      Ignore matching file or folder (repeatable)', '  -d, --max-depth <n>     Maximum directory depth to traverse', '      --dirs-first        List directories before files', '      --no-dirs-first     Sort directories and files together', '      --no-hidden         Exclude dotfiles and dotfolders', '      --root-name <name>  Override the displayed root name', '  -v, --version           Show version', '  -h, --help              Show this help message', '']);
}).call(this);
