module

public import VersoSlides
public import Slides

open VersoSlides

/-- The stylesheet is read when the slides are generated, so that an edit to `latech.css` takes
effect on the next run without rebuilding this file. -/
public def main : IO UInt32 := do
  let css ← IO.FS.readFile "latech.css"
  let latechCss : CssFile := { filename := "latech.css", contents := ⟨css⟩ }
  slidesMain
    (config := { theme := "white", slideNumber := true, transition := "slide",
                 width := 1280, height := 720, extraCss := #[latechCss] })
    (doc := %doc Slides)
