module

public import VersoSlides
public import Slides

open VersoSlides

public def main : IO UInt32 :=
  slidesMain
    (config := { theme := "black", slideNumber := true, transition := "slide",
                 width := 1280, height := 720 })
    (doc := %doc Slides)
