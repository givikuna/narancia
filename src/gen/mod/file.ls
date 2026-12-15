(const fs = require 'fs')
(const path = require 'path')

(require! {
    '../../../lib/lib': {
        should-ignore,
        sort-nodes
    }
})

(export walk-dir = (dir-path, rel-prefix, depth, config) -->
    (if ((&&) ((!=) null config.max-depth), ((>=) depth, config.max-depth))
        (return []))

    (entries = null)
    (try
        (entries = fs.readdir-sync dir-path, { with-file-types: true })
    catch
        (return []))

    (const nodes = [])
    (for entry in entries
        (const name = entry |> (.name))
        (const rel = do
                        (if ((<) 0 rel-prefix.length)
                            ("#{rel-prefix}/#{name}")
                        else
                            (name)))
        (const is-dir = entry.is-directory!)

        (if (should-ignore name, rel, is-dir, config)
            (continue))

        (if (is-dir)
            (const full = path.join dir-path, name)
            (const children = walk-dir full, rel, ((+) 1 depth), config)
            (nodes.push (do
                            (const named = { name: name, is-dir: yes })
                            (const node  = named with children: children)
                            (node)))
        else
            (nodes.push { name: name, is-dir: no })))

    (sort-nodes nodes, config.dirs-first))

(export walk-fs = (root-dir, config) -->
    (const root-name = (do
                            (if ((isnt) null config.root-name)
                                (config.root-name)
                            else
                                (path.basename root-dir)))
    (const children = walk-dir root-dir, '' 0 config)
    (((v1, v2, v3) -->
        * name     : v1
          is-dir   : v2
          children : v3) root-name, yes, children)))
