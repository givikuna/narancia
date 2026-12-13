(const cli = require './cli/main')
(const json-mod = require './json/main')
(const gen = require './gen/main')
(const out = require './out/main')

(require! {
    './cli/options': {VERSION, HELP_TXT}
})

(export const run = (argv) -->
    (try
        (const cli-opts = cli.parse argv)

        (if (cli-opts.help)
            (process.stdout.write HELP_TXT)
            (return))

        (if (cli-opts.version)
            (process.stdout.write "narancia #{VERSION}\n")
            (return))

        (const config = json-mod.resolve-config cli-opts)
        (const json-data = (do
                                (if ((isnt) null ((.from-json) config))
                                    (config
                                        |> (.from-json)
                                        |> (json-mod.read-json-tree))
                                else
                                    (null))))

        (const output = gen.generate config, json-data)

        (out.emit output, config)
    catch {err}
        (process.stderr.write "narancia #{err.message}\n")
        (process.exit-code = 1)))
