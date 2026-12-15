#!/usr/bin/env nu

def main [
    amount: int = 1
    layer?: int
] {
    let ver_file: string = ".version"

    if not ($ver_file | path exists) {
        error make { msg: ".version not found; run this script from the repository root" }
    }

    let current = (open --raw $ver_file | str trim)
    if ($current | is-empty) {
        error make { msg: ".version is empty" }
    }

    let parts: list = ($current | split row ".")
    let count: int = ($parts | length)

    let idx: int = if ($layer == null) {
        $count - 1
    } else {
        if ($layer < 1) or ($layer > $count) {
            error make { msg: $"Layer ($layer) out of range: expected 1 to ($count) for version '($current)'" }
        }
        $layer - 1
    }

    let raw_part = ($parts | get $idx)
    if ($raw_part !~ '^\d+$') {
        error make { msg: $"Segment ($idx + 1) '($raw_part)' is not a non-negative integer" }
    }

    let new_val: int = (($raw_part | into int) + $amount)
    if ($new_val < 0) {
        error make { msg: $"Resulting version segment cannot be negative: ($new_val)" }
    }

    let next_ver: string = (
        $parts
        | enumerate
        | each {|it| if $it.index == $idx { $new_val | into string } else { $it.item } }
        | str join "."
    )

    $next_ver | save --force --raw $ver_file
    print $"bumped .version: ($current) -> ($next_ver)"
}
