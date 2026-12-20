<code id="lispCodeBlock">;;; ==========================================================================
;;; ROPAREA.LSP — Nepal Ropani-Aana-Paisa-Daam & Bigha-Kattha-Dhur Labeler
;;; Command : ROPAREA
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/ropani-aana-area-label-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun _roparea-fmt-rapd (areaSqm / totalDaam rVal remA aVal remP pVal dVal)
  ;; 1 Ropani = 508.737047 sq.m = 256 Daam
  (setq totalDaam (* (/ areaSqm 508.737047) 256.0)
        rVal (fix (/ totalDaam 256.0))
        remA (- totalDaam (* rVal 256.0))
        aVal (fix (/ remA 16.0))
        remP (- remA (* aVal 16.0))
        pVal (fix (/ remP 4.0))
        dVal (- remP (* pVal 4.0)))
  (strcat (itoa rVal) "-" (itoa aVal) "-" (itoa pVal) "-" (rtos dVal 2 2) " R-A-P-D")
)

(defun _roparea-fmt-bkd (areaSqm / totalDhur bVal remK kVal dVal)
  ;; 1 Bigha = 6772.631616 sq.m = 400 Dhur
  (setq totalDhur (* (/ areaSqm 6772.631616) 400.0)
        bVal (fix (/ totalDhur 400.0))
        remK (- totalDhur (* bVal 400.0))
        kVal (fix (/ remK 20.0))
        dVal (- remK (* kVal 20.0)))
  (strcat (itoa bVal) "-" (itoa kVal) "-" (rtos dVal 2 2) " B-K-D")
)

(defun c:ROPAREA ( / *error* doc oldCmd mode th ss i ent obj minPt maxPt pMin pMax cx cy areaSqm unitStr txtStr okCount)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nROPAREA Error: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-StartUndoMark doc)
  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (initget "Ropani Bigha Both")
  (setq mode (getkword "\nLabel system [Ropani/Bigha/Both] <Ropani>: "))
  (if (null mode) (setq mode "Ropani"))

  (initget 6)
  (setq th (getreal (strcat "\nSpecify text height <" (rtos (getvar "TEXTSIZE") 2 2) ">: ")))
  (if (null th) (setq th (getvar "TEXTSIZE")))

  (princ "\nSelect closed parcel polylines, circles, or regions (1 unit = 1 meter): ")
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
                  areaSqm (vlax-curve-getArea obj))
            (cond
              ((= mode "Ropani") (setq unitStr (_roparea-fmt-rapd areaSqm)))
              ((= mode "Bigha")  (setq unitStr (_roparea-fmt-bkd areaSqm)))
              (T (setq unitStr (strcat (_roparea-fmt-rapd areaSqm) "\\P" (_roparea-fmt-bkd areaSqm))))
            )
            (setq txtStr (strcat unitStr "\\P(" (rtos areaSqm 2 2) " sq.m)"))
            (entmakex
              (list
                (cons 0 "MTEXT")
                (cons 100 "AcDbEntity")
                (cons 100 "AcDbMText")
                (cons 10 (list cx cy 0.0))
                (cons 40 th)
                (cons 71 5)
                (cons 1 txtStr)
              )
            )
            (setq okCount (1+ okCount))
          )
        )
        (setq i (1+ i))
      )
      (princ (strcat "\nROPAREA complete: labeled " (itoa okCount) " parcel(s)."))
    )
    (princ "\nNo valid closed boundaries selected.")
  )

  (setvar "CMDECHO" oldCmd)
  (vla-EndUndoMark doc)
  (princ)
)</code>
