(const fs   = require \fs   )
(const path = require \path )

(export emit = (content, config) -->
    (const payload = (do
                        (if (content.endsWith('\n'))
                            (content)
                        else
                            "#{content}\n")))
    (if (config.file)
        (\utf8
            |> ((target) ->
                ((curry$ fs.write-file-sync) target, payload)) (
                    (do
                        (if (path.is-absolute config.output-file)
                            (config.output-file)
                        else
                            (path.join config.dir, config.output-file)))
                        ))
    else
        (process.stdout.write payload)))
