#set page(
    width: auto,
    height: auto,
    margin: 1em,
    fill: white,
)

#import "/lib.typ" as autograph: diagram, node, edge

#diagram(
  graph-options: (rankdir: ltr),
  node(<foo>),
  node(<bar>),
  node(<baz>),
  edge(<foo>, <bar>, alabel: [Straight], alabel-angle: 90deg),
  edge(<foo>, <baz>, alabel: ((body: [Tail], pos: start), (body: [Head], pos: end))),
)
