
;;
;;  _____ ___ ____ ___   ___    ____  _          _      _         _   
;; |_   _|_ _/ ___( _ ) / _ \  |  _ \(_)_  _____| |    / \   _ __| |_ 
;;   | |  | | |   / _ \| | | | | |_) | \ \/ / _ \ |   / _ \ | '__| __|
;;   | |  | | |__| (_) | |_| | |  __/| |>  <  __/ |  / ___ \| |  | |_ 
;;   |_| |___\____\___/ \___/  |_|   |_/_/\_\___|_| /_/   \_\_|   \__|
;; 

#|

This is a test to see how we can render low resolution TIC80 fantasy computer style
graphics at a larger resolution without applying anti-aliasing. The technique is 
for the (render-test ... ) function to render to a low resolution texture and then
render the texture at a higher resolution.

This might be one approach to give Sketch the ability to render out TIC80 style
pixel art without applying anti-aliasing. 

If something like this were implemented, perhaps we can tell Sketch how to
render in this style like this:

(defsketch my-pixel-demo ((title "My Pixel Demo")
                             (lowres-x 200)
                             (lowres-y 100)
                             (highres-x 1200)
                             (highres-y 600))

....
)

... just a thought for future consideration.


INSTRUCTIONS:
--
1. Load the package: (ql:quickload :tic80-pixel-art)
2. Run the demo: (tic80-pixel-art:renderer-with-scaling)
3. Press ESC to close the demo.

|#


(defpackage #:tic80-pixel-art
  (:use #:cl #:sdl2)
  (:export #:renderer-with-scaling 
           #:renderer-no-scaling ))

(in-package #:tic80-pixel-art)


;; change these resolutions to whatever you want.
(defparameter *logical-w* 200) ;; <-- low res texture
(defparameter *logical-h* 100) ;; <-- low res texture
(defparameter *window-w* 1600) ;; <-- high res final render window
(defparameter *window-h* 800) ;; <-- high res final render window

;; used for the spinning line animation
(defparameter *angle* 0.0)

(defun test-render-clear (renderer)
  (sdl2:set-render-draw-color renderer 0 0 0 255)
  (sdl2:render-clear renderer))

(defun draw-line (renderer)
  (sdl2:set-render-draw-color renderer 15 240 75 255)
  (sdl2:render-draw-line renderer 15 15  185 85))

(defun draw-line-spinning (renderer)
  (let* ((center-x 100)
         (center-y 50)
         (half-len 65)          ; 130 / 2
         (x1 (round  (+ center-x (* half-len (cos *angle*)))))
         (y1 (round  (+ center-y (* half-len (sin *angle*)))))
         (x2 (round  (+ center-x (* half-len (cos (+ *angle* pi))))))
         (y2 (round (+ center-y (* half-len (sin (+ *angle* pi)))))))
    (sdl2:set-render-draw-color renderer 255 80 80 255)
    (sdl2:render-draw-line renderer x1 y1  x2 y2))
  (incf *angle* 0.05))

(defun draw-rect (renderer)
  (sdl2:set-render-draw-color renderer 0 245 255 155)
  (sdl2:render-draw-rect renderer (sdl2:make-rect 15 15 35 35)))

(defun draw-rect-fill (renderer)
  (sdl2:set-render-draw-color renderer 240 116 0 255)
  (sdl2:render-fill-rect renderer (sdl2:make-rect 55 65 15 15)))

(defun draw-circle (renderer cx cy radius)
  "Draw the outline of a circle centered at (cx, cy) with the given radius.
   Color must be set beforehand with SDL2:SET-RENDER-DRAW-COLOR."
  (sdl2:set-render-draw-color renderer 0 245 25 155)
  (let ((offsetx 0)
        (offsety radius)
        (d (- radius 1)))
    (loop while (>= offsety offsetx) do
          ;; Plot the 8 symmetric points
             (sdl2:render-draw-point renderer (+ cx offsetx) (+ cy offsety))
             (sdl2:render-draw-point renderer (+ cx offsety) (+ cy offsetx))
             (sdl2:render-draw-point renderer (- cx offsetx) (+ cy offsety))
             (sdl2:render-draw-point renderer (- cx offsety) (+ cy offsetx))
             (sdl2:render-draw-point renderer (+ cx offsetx) (- cy offsety))
             (sdl2:render-draw-point renderer (+ cx offsety) (- cy offsetx))
             (sdl2:render-draw-point renderer (- cx offsetx) (- cy offsety))
             (sdl2:render-draw-point renderer (- cx offsety) (- cy offsetx))

             ;; Update the decision parameter and offsets
             (cond
               ((>= d (* 2 offsetx))
                (decf d (+ (* 2 offsetx) 1))
                (incf offsetx))
               ((< d (* 2 (- radius offsety)))
                (incf d (- (* 2 offsety) 1))
                (decf offsety))
               (t
                (incf d (* 2 (- offsety offsetx 1)))
                (decf offsety)
                (incf offsetx))))))

(defun draw-circle-filled (renderer cx cy radius)
  "Draw a filled circle centered at (cx, cy) with the given radius.
   Color must be set beforehand with SDL2:SET-RENDER-DRAW-COLOR."
  (sdl2:set-render-draw-color renderer 240 0 230 155)
  (let ((offsetx 0)
        (offsety radius)
        (d (- radius 1)))
    (loop while (>= offsety offsetx) do
          ;; Draw 4 horizontal lines to fill the circle (one per quadrant slice)
             (sdl2:render-draw-line renderer
                                    (- cx offsety) (+ cy offsetx)
                                    (+ cx offsety) (+ cy offsetx))
             (sdl2:render-draw-line renderer
                                    (- cx offsetx) (+ cy offsety)
                                    (+ cx offsetx) (+ cy offsety))
             (sdl2:render-draw-line renderer
                                    (- cx offsetx) (- cy offsety)
                                    (+ cx offsetx) (- cy offsety))
             (sdl2:render-draw-line renderer
                                    (- cx offsety) (- cy offsetx)
                                    (+ cx offsety) (- cy offsetx))

             ;; Same decision parameter updates as the outline version
             (cond
               ((>= d (* 2 offsetx))
                (decf d (+ (* 2 offsetx) 1))
                (incf offsetx))
               ((< d (* 2 (- radius offsety)))
                (incf d (- (* 2 offsety) 1))
                (decf offsety))
               (t
                (incf d (* 2 (- offsety offsetx 1)))
                (decf offsety)
                (incf offsetx))))))

(defun renderer-with-scaling ()
  (sdl2:with-init (:everything)
    (sdl2:with-window (win :title "TIC80 Pixel Art Demo" :flags '(:shown) :w *window-w* :h *window-h* ) ;; big window
      (sdl2:with-renderer (renderer win :flags '(:accelerated))
        ;; we set the low-res-texturehere
        (let (
              (low-res-texture (sdl2:create-texture renderer :rgba8888 :target *logical-w* *logical-h*))
              )
          ;; This computes a centered destination rect (preserves crisp scaling)
          (let* (
                 (scale (min (/ *window-w* *logical-w*) (/ *window-h* *logical-h*)))
                 (dest-w (round (* *logical-w* scale)))
                 (dest-h (round (* *logical-h* scale)))
                 (dest-x (floor (- *window-w* dest-w) 2))
                 (dest-y (floor (- *window-h* dest-h) 2))
                 (dest-rect (sdl2:make-rect dest-x dest-y dest-w dest-h))
                 )
                 ;; The main event loop
                 (sdl2:with-event-loop (:method :poll)
                   (:keyup (:keysym keysym)
                    (when (sdl2:scancode= (sdl2:scancode-value keysym) :scancode-escape)
                      (sdl2:push-event :quit)))
                   (:idle ()
                    ;; Draw everything into the 200x100 low-res texture
                    (sdl2:set-render-target renderer low-res-texture)
                    (sdl2:set-render-draw-color renderer 0 0 0 255)
                    (sdl2:render-clear renderer)
                    ;; Draw some lines, rectengales, etc.
                    (draw-line renderer)
                    (draw-rect renderer)
                    (draw-rect-fill renderer)
                    (draw-circle renderer 88 50 45)
                    (draw-circle-filled renderer 125 25 25)
                    (draw-line-spinning renderer)
                    ;; Switch back to screen and copy the crisp scaled texture
                    (sdl2:set-render-target renderer nil)
                    (sdl2:set-render-draw-color renderer 0 0 0 255)
                    (sdl2:render-clear renderer) ;; black letterbox/pillarbox
                    (sdl2:render-copy renderer low-res-texture :dest-rect dest-rect)
                    ;; Standard loop components
                    (sdl2:render-present renderer)
                    (sdl2:delay 33)
                    ) ;; idle
                   (:quit () t))))))))


;;
;; This function is the original from the cl-sdl2 documentation here: https://github.com/lispgames/cl-sdl2/blob/main/examples/renderer.lisp
;; It was used to generate the updated loop above.  .
;; ---
(defun renderer-no-scaling ()
  (sdl2:with-init (:everything)
    (sdl2:with-window (win :title "TIC80 Pixel Art Demo" :flags '(:shown) :w 200 :h 100)
      (sdl2:with-renderer (renderer win :flags '(:accelerated))
        (sdl2:with-event-loop (:method :poll)
          (:keyup
           (:keysym keysym)
           (when (sdl2:scancode= (sdl2:scancode-value keysym) :scancode-escape)
             (sdl2:push-event :quit)))
          (:idle
           ()
           (test-render-clear renderer)
           
           (draw-line renderer)
           (draw-rect renderer)
           (draw-rect-fill renderer)
           (draw-circle renderer 88 50 45)
           (draw-circle-filled renderer 125 25 25)
           (draw-line-spinning renderer)

           (sdl2:render-present renderer)
           (sdl2:delay 33))
          (:quit () t))))))







