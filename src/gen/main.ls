(const walker = require './walker')

(export format-label = (node) -->
    (if ((not) node.is-dir)
        (node.name)
    else
        (if node.name.ends-with \/ then node.name else "#{node.name}/")))

(export render-tree = (node, prefix = '') ->
    children = (do
        if  (node.is-dir and node.children)
            (node.children.map ((c, i, arr) ->
                (is-last = i === arr.length - 1)
                (branch = if is-last then '└── ' else '├── ')
                (pad = if is-last then '    ' else '│   ')
                ("#{prefix}#{branch}#{render-tree c, prefix + pad}")))
        else [])
    ([format-label node] ++ children).join '\n')

(export generate = (config, json-data) -->
    (let tree = walker.build-tree config, json-data
        (if (config.to-json) then
            (JSON.stringify (walker.to-json tree), null 2)
        else (render-tree tree))))
