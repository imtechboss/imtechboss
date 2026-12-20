<code id="lispCodeBlock">;;; ==========================================================================
;;; AREALBL.LSP — Batch Area Labeler for Closed Polylines, Circles & Regions
;;; Command : AREALBL
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/area-label-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun c:AREALBL ( / *error* doc oldCmd th ss i ent obj minPt maxPt pMin pMax cx cy areaSqm areaHa txtStr okCount)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nAREALBL Error: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-StartUndoMark doc)
  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (initget 6)
  (setq th (getreal (strcat "\nSpecify text height <" (rtos (getvar "TEXTSIZE") 2 2) ">: ")))
  (if (null th) (setq th (getvar "TEXTSIZE")))

  (princ "\nSelect closed polylines, circles, ellipses, splines, or regions: ")
  (setq ss (ssget '((0 . "LWPOLYLINE,POLYLINE,CIRCLE,ELLIPSE,SPLINE,REGION"))))

  (if ss
    (progn
      (setq okCount 0 i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i)
              obj (vlax-ename->vla-object ent))
        (if (or (member (cdr (assoc 0 (entget ent))) '("CIRCLE" "REGION"))
                (vlax-curve-isClosed obj))
          (progn
            (vla-GetBoundingBox obj 'minPt 'maxPt)
            (setq pMin (vlax-safearray->list minPt)
                  pMax (vlax-safearray->list maxPt)
                  cx   (* 0.5 (+ (car pMin) (car pMax)))
                  cy   (* 0.5 (+ (cadr pMin) (cadr pMax)))
                  areaSqm (vlax-curve-getArea obj)
                  areaHa  (/ areaSqm 10000.0)
                  txtStr  (strcat (rtos areaSqm 2 2) " sq.m\\P(" (rtos areaHa 2 4) " ha)"))
            (entmakex
              (list
                (cons 0 "MTEXT")
                (cons 100 "AcDbEntity")
                (cons 100 "AcDbMText")
                (cons 10 (list cx cy 0.0))
                (cons 40 th)
                (cons 71 5) ; Middle-Center justification
                (cons 1 txtStr)
              )
            )
            (setq okCount (1+ okCount))
          )
        )
        (setq i (1+ i))
      )
      (princ (strcat "\nAREALBL complete: labeled " (itoa okCount) " closed boundary(ies)."))
    )
    (princ "\nNo valid objects selected.")
  )

  (setvar "CMDECHO" oldCmd)
  (vla-EndUndoMark doc)
  (princ)
)</code>
