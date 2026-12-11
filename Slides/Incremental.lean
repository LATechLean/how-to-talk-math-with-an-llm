module
public meta import VersoSlides
public import Verso.Doc.Elab
public meta import Verso.Doc.Elab

open Verso Doc Elab
open Lean Elab

/--
Reveals the items of a list one at a time, like Beamer's `\begin{enumerate}[<+->]`.

Usage:
```
:::incremental
1. First item
2. Second item
:::
```

Each list directly inside the directive is followed by a small script that marks every one of its
items as a `reveal.js` fragment.  The script runs while the page loads, before `reveal.js` starts.
-/
@[directive]
public meta def incremental : DirectiveExpanderOf Unit
  | (), stxs => do
    let script : Lean.Html := .raw <|
      "<script>(function(s){var l=s.previousElementSibling;" ++
      "if(l&&(l.tagName==='OL'||l.tagName==='UL'))" ++
      "for(var i=0;i<l.children.length;i++)l.children[i].classList.add('fragment');" ++
      "})(document.currentScript)</script>"
    let blocks ← stxs.mapM fun stx => do
      let b ← elabBlock stx
      ``(Block.concat #[$b, Block.other (VersoSlides.BlockExt.ofHtml $(quote script)) #[]])
    ``(Block.concat #[$blocks,*])
