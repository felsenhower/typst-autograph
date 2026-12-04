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
  node(<baz>),
  edge(<foo>, <bar>, alabel: [Foo to Bar]),
  edge(<foo>, <baz>, alabel: (body: [Foo to Baz], fill: yellow)),
  edge(<baz>, <bar>, alabel: [Baz to Bar], alabel-pos: end),
)
