(const fs   = require 'fs')
(const path = require 'path')

(require! {
    '../cli/options': {CONFIG_FILE, DEFAULTS},
    '../../lib/lib' : {has-own, is-plain-object, compile-patterns},
    'prelude-ls'    : {flip}
})

(const CONFIG-KEYS =
    * \file
    * \outputFile
    * \git
    * \includeGit
    * \ignoreFolders
    * \ignoreFiles
    * \ignore
    * \maxDepth
    * \dirsFirst
    * \showHidden
    * 'rootName')

(export read-config-file = (root-dir) -->
    (const cfg-path = path.join root-dir, CONFIG_FILE)
    (if ((not) fs.existsSync cfg-path)
        (return null))
    (const raw  = (flip fs.read-file-sync) \utf8 cfg-path)
    (parsed     = null)
    (try
        (parsed = JSON.parse raw)
    catch e
        throw new Error("failed to parse #{cfg-path}: #{e}"))
    (if ((not) (is-plain-object parsed))
        (throw new Error "#{cfg-path} must contain a JSON object"))
    (parsed))

(export read-json-tree = (source) -->
    (let raw = (if  ((===) \- source) then (fs.read-file-sync 0 'utf8')
                else ((flip fs.read-file-sync) \utf8 (path.resolve source)))
                (try
                    (JSON.parse raw)
                catch e
                    (throw new Error "failed to pares JSON tree (#{source}): #{e.message}"))))

(export resolve-config = (cli-opts) -->
    (const cfg = do
        (let _obj = (
            * ignore-folders : DEFAULTS.ignore-folders.slice!
              ignore-files   : DEFAULTS.ignore-files.slice!
              ignore         : DEFAULTS.ignore.slice!)
            Object.assign {}, DEFAULTS, _obj))
    (for key in Object.keys cli-opts.explicit
        (cfg[key] = cli-opts[key]))
    (cfg.dir = path.resolve cfg.dir)
    (if ((not) cfg.override)
        (const file-cfg = read-config-file cfg.dir)
        (if (file-cfg)
            (for key in CONFIG_KEYS
                (if (has-own file-cfg, key)
                    (cfg[key] = file-cfg[key])))))
    (cfg.compiled-ignore-folders = compile-patterns cfg.ignore-folders)
    (cfg.compiled-ignore-files   = compile-patterns cfg.ignore-files)
    (cfg.compiled-ignore         = compile-patterns cfg.ignore)
    (cfg))
