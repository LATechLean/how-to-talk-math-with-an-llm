import VersoSlides
import Slides

open VersoSlides

def main : IO UInt32 :=
  slidesMain
    (config := { theme := "black", slideNumber := true, transition := "slide",
                 width := 1280, height := 720 })
    (doc := %doc Slides)
