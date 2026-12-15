(export has-own = (obj, key) -->
    (and) ((not) ((is) null obj)), (Object.prototype.has-own-property.call obj, key))

(export is-plain-object = -->
    (and) ((and) ((!=) null it), ((is) \object (typeof it))), ((not) Array.isArray it))

(export normalize-rel = --> it.replace /\\/g, "\/")

(export glob-to-regex = (pattern) -->
    (const f = -->
        switch it
        case '**/' then return '(?:.*/)?'
        case '**'  then return '.*'
        case '*'   then return '[^/]*'
        case '?'   then return '[^/]'
        default    then (+) '\\' it)

    (const body = pattern.replace /(\*\*\/|\*\*|\*|\?|[.+^${}()|[\]\\])/g, f)

    (new RegExp "^#{body}$"))

(export compile-patterns = (patterns) -->
    (const xs = (if (patterns |> Array.isArray)
            then patterns
            else []))
    (const cmp-xs = [])

    (for p in xs
        (if (((!==) \string (typeof p)) or ((===) 0 (p |> (.length))))
            then
                (continue))
        (const raw-m = (p
                        |> (normalize-rel)
                        |> (.replace /\/+$/ '')))

        (cmp-xs.push (
            * raw       : raw-m
              has-slash : ((>=) ((.index-of '/') <| raw-m), 0)
              regex     : (raw-m |> glob-to-regex)
        )))
    (cmp-xs))

(export matches-patterns = (name, rel-path, compiled) -->
    (const rel = normalize-rel rel-path)

    (for pat in compiled
        (if (pat.has-slash)
            (if pat.regex.test rel then return yes)
        else
            (if ((or) (pat.regex.test name), (pat.regex.test rel))
                (return on))))
    (no))

(export should-ignore = (name, rel-path, is-dir, config) -->
    (if ((===) '.git' name)
        (return (not) (.include-git) config))
    (if ((config)
            |> (.show-hidden)
            |> (not)
            |> ((and) (name
                        |> (.starts-with '.'))))
        (return on))
    (if (matches-patterns name, rel-path, (config.compiled-ignore))
        (return yes))
    (if (is-dir)
        (return (config
                    |> (.compiled-ignore-folders)
                    |> (matches-patterns name, rel-path))))
    (config
        |> (.compiled-ignore-files)
        |> (matches-patterns name, rel-path)))

(export sort-nodes = (nodes, dirs-first) -->
    nodes
        |> (.slice!)
        |> (.sort ((a, b) ->
                    (if ((&&) (dirs-first), ((!==) a.is-dir, b.is-dir))
                        (if a.is-dir then -1 else 1)
                    else (a.name.locale-compare b.name)))))

