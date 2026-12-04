#import "./dependencies.typ": fletcher

#let auto-label-keys = ("body", "pos", "fill", "angle")

#let max-auto-labels = 3

#let check-auto-label-pos(pos) = {
    if not (pos == start or pos == center or pos == end) {
        panic("alabel position must be one of auto, start, center, or end, got " + repr(pos))
    }
}

#let check-auto-label-fill(fill) = {
    if not (fill == none or type(fill) in (color, gradient, tiling)) {
        panic("alabel fill must be auto, none, a color, a gradient, or a tiling, got " + repr(fill))
    }
}

#let check-auto-label-angle(ang) = {
    if type(ang) != angle {
        panic("alabel angle must be auto or an angle, got " + repr(ang))
    }
}

/// Validates the `alabel*` arguments of an edge and returns a list of auto labels.
///
/// Each auto label is a dictionary with the keys `body`, `pos`, `fill`, and `angle`.
/// For all options other than `alabel`, `auto` means "not given".
#let parse-auto-labels(
    alabel: none,
    alabel-pos: auto,
    alabel-fill: auto,
    alabel-angle: auto,
) = {
    if alabel == none {
        for (name, value) in (
            ("alabel-pos", alabel-pos),
            ("alabel-fill", alabel-fill),
            ("alabel-angle", alabel-angle),
        ) {
            if value != auto {
                panic("Edge argument \"" + name + "\" requires \"alabel\".")
            }
        }
        return ()
    }

    let is-array = type(alabel) == array
    if is-array and alabel-pos != auto {
        panic("Edge argument \"alabel-pos\" can not be used if \"alabel\" is an array. Set \"pos\" on each entry instead.")
    }
    let entries = if is-array { alabel } else { (alabel,) }
    if entries.len() == 0 or entries.len() > max-auto-labels {
        panic("alabel must contain between 1 and " + str(max-auto-labels) + " labels, got " + str(entries.len()))
    }

    // An entry value of `auto` falls back to the edge-wide option, then to the default.
    let resolve(entry, key, edge-wide, default) = {
        let value = entry.at(key, default: auto)
        if value == auto { value = edge-wide }
        if value == auto { default } else { value }
    }

    let result = ()
    for entry in entries {
        let entry = if type(entry) == dictionary { entry } else { (body: entry) }
        for key in entry.keys() {
            if not auto-label-keys.contains(key) {
                panic("Unknown alabel key \"" + key + "\", expected one of " + repr(auto-label-keys))
            }
        }
        if not entry.keys().contains("body") {
            panic("alabel dictionary must contain a \"body\".")
        }
        let body = entry.body
        if type(body) not in (str, content) {
            panic("alabel body must be content or a string, got " + repr(body))
        }
        let pos = resolve(entry, "pos", alabel-pos, center)
        let fill = resolve(entry, "fill", alabel-fill, none)
        let ang = resolve(entry, "angle", alabel-angle, 0deg)
        check-auto-label-pos(pos)
        check-auto-label-fill(fill)
        check-auto-label-angle(ang)
        result.push((body: body, pos: pos, fill: fill, angle: ang))
    }

    let positions = result.map(l => l.pos)
    for (i, pos) in positions.enumerate() {
        if positions.slice(0, i).contains(pos) {
            panic("alabel positions must be unique, got " + repr(pos) + " more than once.")
        }
    }
    result
}

/// The Graphviz label that corresponds to an `alabel` position.
#let graphviz-label-name(pos) = {
    assert((start, center, end).contains(pos))
    if pos == start { "taillabel" }
    else if pos == end { "headlabel" }
    else { "label" }
}

/// The fletcher node that is both measured and drawn for an auto label.
/// All styles are set explicitly so that diagram and graph options can't interfere.
#let auto-label-node(position, auto-label) = {
    let body = box(
        // Mirrored from https://github.com/fletcher-package/fletcher/blob/v0.6.0/src/edges.typ#L136
        auto-label.body,
        baseline: horizon,
        outset: 2pt,
        fill: auto-label.fill,
    )
    // Graphviz's layout can get pretty tight,
    // so we add some padding around the label.
    let padded-body = box(
        body,
        inset: 0.6em,
    )
    fletcher.node(
        position,
        rotate(
            -auto-label.angle,
            reflow: true,
            padded-body,
        ),
        shape: none,
        stroke: none,
        fill: none,
        inset: 0pt,
        outset: 0pt,
        extrude: 0pt,
    )
}

#let test-parse-auto-labels-single() = {
    let labels = parse-auto-labels(alabel: [x], alabel-pos: start)
    assert.eq(labels.len(), 1)
    assert.eq(labels.at(0).pos, start)
    assert.eq(labels.at(0).fill, none)
    assert.eq(labels.at(0).angle, 0deg)
}

#let test-parse-auto-labels-array() = {
    let labels = parse-auto-labels(
        alabel: ([a], (body: [b], pos: end), (body: [c], pos: start, angle: 90deg)),
        alabel-fill: red,
    )
    assert.eq(labels.map(l => l.pos), (center, end, start))
    assert.eq(labels.map(l => l.fill), (red, red, red))
    assert.eq(labels.map(l => l.angle), (0deg, 0deg, 90deg))
}

#let test-parse-auto-labels-none() = {
    assert.eq(parse-auto-labels(), ())
}

#let panic-on-alabel-pos-with-array() = {
    parse-auto-labels(alabel: ([a], [b]), alabel-pos: start)
}

#let panic-on-duplicate-alabel-pos() = {
    parse-auto-labels(alabel: ([a], [b]))
}

#let panic-on-too-many-alabels() = {
    parse-auto-labels(alabel: ((body: [a], pos: start), [b], (body: [c], pos: end), (body: [d], pos: start)))
}

#let panic-on-invalid-alabel-pos() = {
    parse-auto-labels(alabel: [a], alabel-pos: top)
}

#let panic-on-invalid-alabel-angle() = {
    parse-auto-labels(alabel: [a], alabel-angle: 5)
}

#let panic-on-alabel-option-without-alabel() = {
    parse-auto-labels(alabel-fill: red)
}
