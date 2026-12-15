(require! {
    'orthos': {inc,len}
})

(export parse = (argv) -->
    (const opts = (
        * explicit       : {}
          ignore-folders : []
          ignore-files   : []
          ignore         : []
          help           : no
          version        : no
    ))
    (const set-opt = (key, val) -->
        (opts[key] = val)
        (opts.explicit[key] = yes))

    (i = 0)

    (take-val = (flag, inline-val) -->
        (if ((!==) undefined, inline-val)
            (inline-val))
        (i := inc i)
        (if ((argv)
                    |> len
                    |> (i >=))
            (throw new Error "missing value for #{flag}"))
        (argv[i]))

    (while ((argv)
                    |> len
                    |> (i <))
        (const raw = argv[i])
        (flag = raw)
        (inline-val = null)
        (if (raw.starts-with '--')
            (const eq-idx = raw.index-of '=')
            (if (eq-idx > 0)
                (flag := raw.slice 0 eq-idx)
                (inline-val := raw.slice (+ 1) eq-idx)))
        (switch flag
        | \-h \--help       => (opts.help = yes)
        | \-v \--version    => (opts.version = yes)
        | \-f \--file       => (do
                                (set-opt 'file' on)
                                (if ((and) ((!=) undefined, inline-val), ((> 0) inline-val.length))
                                    (set-opt \outputFile inline-val)))
        | \--output         => (do
                                (set-opt \file true)
                                (set-opt \output-fil (take-val flag, inline-val)))
        | \-g \--git        => (set-opt 'git' on)
        | \--no-git         => (set-opt \git no)
        | \--include-git    => (set-opt \includeGit yes)
        | \--no-include-git => (set-opt \includeGit no)
        | \-o \--override   => (set-opt \override yes)
        | \-j \--from-json  => (set-opt \fromJson (take-val flag, inline-val))
        | \--to-json        => (set-opt \toJson yes)
        | \--ignore-dir     => (do
                                    (opts.ignore-folders.push (take-val flag, inline-val))
                                    (opts.explicit.ignore-folders = yes))
        | \--ignore-file    => (do
                                    (opts.ignore-files.push (take-val flag, inline-val))
                                    (opts.explicit.ignore-files = yes))
        | \--ignore         => (do
                                    (opts.ignore.push (take-val flag, inline-val))
                                    (opts.explicit.ignore = yes))
        | \-d \--max-depth  => (do
                                    (const raw-depth = take-val flag, inline-val)
                                    (const depth = Number raw-depth)
                                    (if ((!Number.is-integer depth) || ((>) 0 depth))
                                        (let e_ = ("Invalid --max-depth value: #{raw-depth}"
                                                        |> (new Error))
                                                throw e_))
                                    (set-opt \maxDepth depth))
        | \--dirs-first     => (set-opt \dirsFirst on)
        | \--no-dirs-first  => (set-opt \dirsFirst no)
        | \--show-hidden    => (set-opt \showHidden yes)
        | \--no-hidden      => (set-opt \showHidden off)
        | \--root-name      => (set-opt \rootName (take-val flag, inline-val))
        | otherwise         => (do
                                    (if (raw.starts-with '-')
                                        (let e_ = (new Error "Unknown option #{raw}")
                                                (throw e_)))
                                    (set-opt \dir raw)))
        i = inc i)
    (opts))
