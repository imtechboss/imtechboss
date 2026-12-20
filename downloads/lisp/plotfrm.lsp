<code id="lispCodeBlock">;;; ==========================================================================
;;; PLOTFRM.LSP — Scaled Survey Sheet Border, Neatline & Title Block Generator
;;; Command : PLOTFRM
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/plot-frame-title-block-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun _plotfrm-rect (pt1 pt2 / x1 y1 x2 y2)
  (setq x1 (car pt1) y1 (cadr pt1)
        x2 (car pt2) y2 (cadr pt2))
  (entmakex
    (list
      (cons 0 "LWPOLYLINE")
      (cons 100 "AcDbEntity")
      (cons 100 "AcDbPolyline")
      (cons 90 4)
      (cons 70 1)
      (cons 10 (list x1 y1))
      (cons 10 (list x2 y1))
      (cons 10 (list x2 y2))
      (cons 10 (list x1 y2))
    )
  )
)

(defun _plotfrm-line (pA pB)
  (entmakex
    (list
      (cons 0 "LINE")
      (cons 10 (list (car pA) (cadr pA) 0.0))
      (cons 11 (list (car pB) (cadr pB) 0.0))
    )
  )
)

(defun _plotfrm-mtext (pt h just str)
  (entmakex
    (list
      (cons 0 "MTEXT")
      (cons 100 "AcDbEntity")
      (cons 100 "AcDbMText")
      (cons 10 (list (car pt) (cadr pt) 0.0))
      (cons 40 h)
      (cons 71 just)
      (cons 1 str)
    )
  )
)

(defun c:PLOTFRM ( / *error* doc oldCmd sz mmW mmH sc p0 k w h m gridStep x gx y gy tbW tbH tbX tbY projTxt)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nPLOTFRM Error: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-StartUndoMark doc)
  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (initget "A4 A3 A1 A0")
  (setq sz (getkword "\nSelect sheet size [A4/A3/A1/A0] <A3>: "))
  (if (null sz) (setq sz "A3"))

  (cond
    ((= sz "A4") (setq mmW 297.0 mmH 210.0))
    ((= sz "A3") (setq mmW 420.0 mmH 297.0))
    ((= sz "A1") (setq mmW 841.0 mmH 594.0))
    (T           (setq mmW 1189.0 mmH 841.0))
  )

  (initget 6)
  (setq sc (getreal "\nEnter plot scale denominator 1:N (e.g., 500 for 1:500) <500>: "))
  (if (null sc) (setq sc 500.0))

  (setq projTxt (getstring T "\nProject / Sheet Title <TOPOGRAPHIC SURVEY PLAN>: "))
  (if (or (null projTxt) (= projTxt "")) (setq projTxt "TOPOGRAPHIC SURVEY PLAN"))

  (initget 6)
  (setq gridStep (getreal "\nCoordinate grid tick spacing in meters (0 to skip) <50>: "))
  (if (null gridStep) (setq gridStep 50.0))

  (setq p0 (getpoint "\nPick lower-left corner of outer plot sheet: "))
  (if p0
    (progn
      ;; 1 drawing unit = 1 meter -> ground span = sheet_mm * (N / 1000)
      (setq k (/ sc 1000.0)
            w (* mmW k)
            h (* mmH k)
            m (* 10.0 k)
            tbW (* 110.0 k)
            tbH (* 32.0 k)
            tbX (- (+ (car p0) w) m tbW)
            tbY (+ (cadr p0) m))

      ;; Outer paper border & inner neatline
      (_plotfrm-rect p0 (list (+ (car p0) w) (+ (cadr p0) h)))
      (_plotfrm-rect (list (+ (car p0) m) (+ (cadr p0) m))
                     (list (- (+ (car p0) w) m) (- (+ (cadr p0) h) m)))

      ;; Title block panel
      (_plotfrm-rect (list tbX tbY) (list (+ tbX tbW) (+ tbY tbH)))
      (_plotfrm-line (list tbX (+ tbY (* 11.0 k))) (list (+ tbX tbW) (+ tbY (* 11.0 k))))
      (_plotfrm-line (list tbX (+ tbY (* 21.0 k))) (list (+ tbX tbW) (+ tbY (* 21.0 k))))

      (_plotfrm-mtext (list (+ tbX (* 4.0 k)) (+ tbY (* 26.5 k))) (* 3.2 k) 4 projTxt)
      (_plotfrm-mtext (list (+ tbX (* 4.0 k)) (+ tbY (* 16.0 k))) (* 2.4 k) 4
                      (strcat "SCALE 1:" (rtos sc 2 0) "  |  SHEET " sz " HORIZ"))
      (_plotfrm-mtext (list (+ tbX (* 4.0 k)) (+ tbY (* 5.5 k))) (* 2.1 k) 4
                      "DATUM: WGS84 UTM  |  UNITS: METERS")

      ;; Optional Easting/Northing grid tick marks along neatline edges
      (if (> gridStep 0.0)
        (progn
          (setq gx (* gridStep (fix (1+ (/ (+ (car p0) m) gridStep)))))
          (while (< gx (- (+ (car p0) w) m))
            (_plotfrm-line (list gx (+ (cadr p0) m)) (list gx (+ (cadr p0) m (* 3.0 k))))
            (_plotfrm-line (list gx (- (+ (cadr p0) h) m)) (list gx (- (+ (cadr p0) h) m (* 3.0 k))))
            (setq gx (+ gx gridStep))
          )
          (setq gy (* gridStep (fix (1+ (/ (+ (cadr p0) m) gridStep)))))
          (while (< gy (- (+ (cadr p0) h) m))
            (_plotfrm-line (list (+ (car p0) m) gy) (list (+ (car p0) m (* 3.0 k)) gy))
            (_plotfrm-line (list (- (+ (car p0) w) m) gy) (list (- (+ (car p0) w) m (* 3.0 k)) gy))
            (setq gy (+ gy gridStep))
          )
        )
      )

      (princ (strcat "\nPLOTFRM created " sz " sheet (" (rtos w 2 2) "m x " (rtos h 2 2) "m) at 1:" (rtos sc 2 0) "."))
    )
    (princ "\nCommand cancelled.")
  )

  (setvar "CMDECHO" oldCmd)
  (vla-EndUndoMark doc)
  (princ)
)</code>
