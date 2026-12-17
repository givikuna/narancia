(const fs       = require 'fs')
(const path     = require 'path')
(const cp       = require 'child_process')
(const file-mod = require './file')

(require! {
    '../../../lib/lib': {should-ignore, sort-nodes},
    'prelude-ls': {filter,head,flip,tail},
    'orthos': {len}
})

(export run-git = ((args, cwd) -->
    (
        * cwd        : cwd
          encoding   : \utf8
          stdio      : <[ ignore pipe pipe ]>
          max-buffer : (*) 64 1024 1024
    )
        |> ((curry$ cp.exec-file-sync) \git args)))

(export is-git-repo = (root-dir) -->
    (try
        (let out = run-git [ \rev-parse \--is-inside-work-tree ] root-dir
            ((===) \true out.trim!))
    catch
        (no)))

(export list-tracked = (root-dir) -->
    (root-dir
        |> run-git [ \ls-files \-z ]
        |> (.split '\0')
        |> filter (-> (it
                            |> len
                            |> (> 0)))))

(export insert-tracked-path = (root-map, rel-path, config) -->
    (walk = (cursor, parts, prefix, depth) -->
        (if ((is) 0 (len parts))
            (return))
        (const part = head parts)
        (const rest = tail parts)
        (const is-dir = ((> 0) << len) rest)
        (const next-prefix = if prefix then "#{prefix}/#{part}" else then part)
        (if (should-ignore part, next-prefix, is-dir, config)
            (return))
        (if ((and) (config.max-depth != null), (depth >= config.max-depth))
            (return))
        (if ((not) is-dir)
            (cursor[part] = { is-dir: no })
            (return))
        (if ((not) cursor[part])
            (cursor[part] = { is-dir: yes, children: {} }))
        (walk cursor[part].children, rest, next-prefix, ((+) 1 depth)))
    (walk root-map, (rel-path.split '/'), '' 0))

(export map-to-nodes = (dir-map, dirs-first) -->
    (const nodes = [])
    (for name in Object.keys dir-map
        (const entry = dir-map[name])
        (if (entry.is-dir)
            (nodes.push (
                * name     : name
                  is-dir   : yes
                  children : map-to-nodes entry.children, dirs-first))
        else
            nodes.push (
                * name   : name
                  is-dir : no
            )))
    (sort-nodes nodes, dirs-first))

(export walk-git = (root-dir, config) -->
    (if ((not) (is-git-repo root-dir))
        (throw new Error "not a git repository: #{root-dir}"))
    (const root-name = (if   (config.root-name != null) then (config.root-name)
                        else (path.basename root-dir)))
    (const root-map = {})
    (for rel-path in (list-tracked root-dir)
        (insert-tracked-path root-map, rel-path, config))
    (children = map-to-nodes root-map, config.dirs-first)
    (if (config
            |> (.include-git)
            |> (and (config
                        |> (.max-depth)
                        |> (is null)
                        |> (|| (config
                                    |> (.max-depth)
                                    |> (> 0))))))
        (const git-path = (flip path.join) \.git root-dir)
        (if (fs.exists-sync git-path)
            (const stat = fs.stat-sync git-path)
            (if (stat.is-directory!)
                (const git-children = file-mod.walk-dir git-path, \.git 1 config)
                (children.push (
                    * name     : \.git
                      is-dir   : yes
                      children : git-children)))
        else
            (children.push (
                * name   : \.git
                  is-dir : no
            )))
        (children := sort-nodes children, config.dirs-first))
    (
        * name     : root-name
          is-dir   : yes
          children : children))
