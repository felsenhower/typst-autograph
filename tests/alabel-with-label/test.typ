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
  edge(<foo>, <bar>, alabel: [Automatic], label: [Fletcher], label-pos: 25%, label-side: right),
)
