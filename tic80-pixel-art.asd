;;;; tic-80-pixel-art.asd

(asdf:defsystem #:tic80-pixel-art
  :description "A demo of rendering low res TIC80 style pixel art at higher resolutions using CL-SDL2"
  :author "Robert Taylor"
  :license  "GPLv3"
  :version "0.0.1"
  :serial t
  :depends-on (#:sdl2)
  :components ((:file "package")
               (:file "tic80-pixel-art")))
