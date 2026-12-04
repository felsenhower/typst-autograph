#set page(
    width: auto,
    height: auto,
    margin: 1em,
    fill: white,
)

#import "@local/autograph:0.2.0": diagram, node, edge
#diagram(
    node(<foo>),
    node(<bar>),
    node(<baz>),
    edge(<foo>, <bar>, stroke: red, alabel: (
        (body: [Tail], fill: red.lighten(50%), pos: start),
        (body: [Middle], fill: red.lighten(50%), pos: center),
        (body: [Head], fill: red.lighten(50%), pos: end),
      )),
    edge(<foo>, <baz>, stroke: orange, alabel: [Default], alabel-fill: orange.lighten(50%)),
    edge(<baz>, <bar>, stroke: green, alabel: [Rotated], alabel-angle: -30deg, alabel-fill: green.lighten(50%)),
)
