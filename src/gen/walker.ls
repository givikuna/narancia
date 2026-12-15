(file-mod = require './mod/file')
(git-mod  = require './mod/git')

(require! {
    '../../lib/lib': {is-plain-object, has-own},
    'prelude-ls': {flip},
    'orthos': {len},
})

(export is-at-node = (val) -->
    (val
        |> is-plain-object
        |> (and (val
                    |> (.name)
                    |> (typeof)
                    |> (=== 'string'))
        |> (and (\type
                    |> has-own val
                    |> (|| (val
                                |> (.children)
                                |> Array.is-array)))))))

(export normalize-ast = (node) -->
    if (do
            (if ((flip has-own) \type node) then
                ((||) ((===) \dir node.type), ((===) \directory node.type))
            else then (Array.is-array node.children)))
        * name   : node.name
          is-dir : yes
    else
        * name   : node.name
          is-dir : no)

(export entries-from-map = (obj) -->
    (const nodes = [])
    (for key in Object.keys obj
        (const val = obj[key])
        (if is-plain-object val
            nodes.push { name : key, is-dir : yes, children : entries-from-map val}
        else if Array.is-array val
            (const children = [])
            (for item in val
                (if (===) \string (typeof item)
                    (children.push { name : item, is-dir : false })
                else if is-ast-node item
                    (children.push normalize-ast item)
                else if is-plain-object item
                    (children.push(...(entries-from-map item)))))
            (nodes.push { name : key, is-dir : true, children : children })
        else do
            (nodes.push { name : key, is-dir : no })))
    (nodes))

(export from-json = (data, fallback-name) -->
    (if (is-ast-node data)
        (return normalize-ast data))
    (if ((not) (is-plain-object data))
        (throw new Error "JSON tree root must be an object"))
    (const keys = Object.keys data)
    (if ((is 1) (len keys))
        (let only-val = data[keys[0]]
                (if ((||) (is-plain-object only-val), (Array.is-array only-val))
                    (return (entries-from-map data)[0]))))
    (
        * name     : (if ((isnt) null fallback-name) then (fallback-name) else then ('.'))
          is-dir   : yes
          children : entires-from-map data
    ))

(export node-to-value = (node) -->
    (if (!node.is-dir)
        (return null))
    (const obj = {})
    (const children = node.children ? [])
    (for child in children
        (obj[child.name] = node-to-value child))
    (obj))

(export to-json = (root) -->
    * [root.name] : node-to-value root)

(export build-tree = (config, json-data) -->
    (if ((isnt) null json-data)
        (from-json json-data, (if ((isnt) null config.root-name) then config.root-name
                               else '.'))
    else if (config.git)
        (git-mod.walk-git config.dir, config)
    else then file-mod.walk-fs config.dir, config))
