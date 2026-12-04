#import "./elements.typ": autograph-element, is-autograph-element, get-class
#import "./util.typ": (
    check-is-of-type,
    check-is-of-type-or-auto,
    name-like-types,
)
#import "./auto-label.typ": parse-auto-labels

#let unsupported-args = (
    "corner-radius",
    "snap-to",
    "snap-method",
    "in-math",
    "path",
)

/// Connects two nodes with an edge. The path of the edge is determined automatically by the layout engine and drawn as a Bézier curve.
///
/// Both `tail` and `head` must refer to nodes that are defined with @node in the same @diagram. Multiple edges between the same pair of nodes are allowed. Edges are directed by default, i.e. they have an arrow at the `head`.
///
/// Unlike `fletcher.edge`, no positional arguments other than `tail` and `head` can be passed. In particular, edge marks have to be given via the `marks` argument and labels via the `label` or `alabel` arguments. The arguments `corner-radius`, `snap-to`, `snap-method`, `in-math`, and `path` are not supported either.
///
/// All other named arguments are passed on to `fletcher.edge`, for example `stroke`, `marks`, `bend`, `extrude`, and `label` (including `label-pos` and friends). Please refer to the #link("https://fletcher-package.github.io/manual/edges.html")[fletcher manual] for details. Arguments that are given here take precedence over all @styling[graph styles].
///
/// *Automatic labels:*
/// The `alabel` argument adds labels whose space is reserved by the layout engine, so they don't overlap other elements. In contrast, fletcher's `label` is placed on the finished edge and does not influence the layout. Both can be used on the same edge.
///
/// `alabel` is either content, a dictionary with the keys `body`, `pos`, `fill`, and `angle`, or an array of up to three of these. By default, a single `alabel` is placed at the middle of the edge. The following options set the defaults for all auto labels of the edge:
/// - `alabel-pos`: Where the label is placed. One of `start` (near the tail), `center` (middle of the edge, the default when `auto`), and `end` (near the head). Not allowed if `alabel` is an array, in which case each entry has its own `pos`, and the positions must be unique.
/// - `alabel-fill`: The fill of the label background, as for `label-fill`. Default: `auto`, i.e. no fill.
/// - `alabel-angle`: The rotation of the label as an angle, where positive angles go anticlockwise as for `label-angle`. Default: `auto`, i.e. `0deg`.
///
/// ```example
/// #diagram(
///   node(<a>), node(<b>), node(<c>),
///   edge(<a>, <b>),
///   edge(<a>, <c>, stroke: blue + 2pt),
///   edge(<b>, <c>, stroke: red, marks: (none, none)),
/// )
/// ```
///
/// - tail (str, label): The name of the node where the edge starts.
/// - head (str, label): The name of the node where the edge ends.
/// - alabel (none, content, str, dictionary, array): The automatic label(s) of the edge. A single label or an array of up to three labels.
/// - alabel-pos (auto, alignment): The position of the label: `start`, `center`, or `end`. If `auto`, `center` is used. Can not be used if `alabel` is an array.
/// - alabel-fill (auto, none, color, gradient, tiling): The fill of the label background. If `auto`, no fill is used.
/// - alabel-angle (auto, angle): The rotation of the label. If `auto`, `0deg` is used.
/// - ..args (arguments): Named arguments that are passed on to `fletcher.edge`.
#let edge(
    tail,
    head,
    alabel: none,
    alabel-pos: auto,
    alabel-fill: auto,
    alabel-angle: auto,
    ..args,
) = {
    check-is-of-type(tail, name-like-types)
    check-is-of-type(head, name-like-types)
    if args.pos().len() > 0 {
        panic("No further positional arguments are supported.")
    }
    for argname in unsupported-args {
        if args.named().keys().contains(argname) {
            panic("Edge argument \"" + argname + "\" is not supported.")
        }
    }
    let auto-labels = parse-auto-labels(
        alabel: alabel,
        alabel-pos: alabel-pos,
        alabel-fill: alabel-fill,
        alabel-angle: alabel-angle,
    )
    autograph-element(
        "edge",
        (
            tail: tail,
            head: head,
            args: args.named(),
            auto-labels: auto-labels,
        )
    )
}

#let is-autograph-edge(e) = {
    (is-autograph-element(e) and get-class(e) == "edge")
}
