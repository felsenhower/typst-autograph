#set page(
    width: auto,
    height: auto,
    margin: 1em,
    fill: white,
)

#import "/lib.typ" as autograph: diagram, node, edge

#diagram(
  node(<foo>),
  node(<bar>),
  edge(<foo>, <bar>, alabel: (
    (body: [Tail], pos: start),
    [Mid],
    (body: [Head], pos: end, fill: orange.lighten(60%)),
  ), alabel-angle: 20deg),
)
