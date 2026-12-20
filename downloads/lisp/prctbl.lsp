<code id="lispCodeBlock">;;; ==========================================================================
;;; PRCTBL.LSP — Cadastral Parcel Bearing, Distance & Area MTEXT Schedule
;;; Command : PRCTBL
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/parcel-dimension-table-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun _prctbl-dms (p1 p2 / dx dy az deg dVal remM mVal sVal)
  (setq dx (- (car p2) (car p1))
        dy (- (cadr p2) (cadr p1))
        az (atan dx dy))
  (if (< az 0.0) (setq az (+ az (* 2.0 pi))))
  (setq deg  (/ (* az 180.0) pi)
        dVal (fix deg)
        remM (* (- deg dVal) 60.0)
        mVal (fix remM)
        sVal (fix (+ 0.5 (* (- remM mVal) 60.0))))
  (if (>= sVal 60) (setq sVal 0 mVal (1+ mVal)))
  (if (>= mVal 60) (setq mVal 0 dVal (1+ dVal)))
  (if (>= dVal 360) (setq dVal (- dVal 360)))
  (strcat (itoa dVal) "%%d" (if (< mVal 10) "0" "") (itoa mVal) "'" (if (< sVal 10) "0" "") (itoa sVal) "\"")
)

(defun c:PRCTBL ( / *error* doc oldCmd ent ed obj pts i n p1 p2 dist bStr rowsTbl tablePt th idx labelPt areaSqm)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nPRCTBL Error: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-StartUndoMark doc)
  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (setq ent (car (entsel "\nSelect closed LWPOLYLINE cadastral parcel boundary: ")))
  (if ent
    (progn
      (setq ed (entget ent)
            obj (vlax-ename->vla-object ent)
            pts '())
      (if (= (cdr (assoc 0 ed)) "LWPOLYLINE")
        (progn
          (foreach grp ed
            (if (= (car grp) 10) (setq pts (cons (cdr grp) pts)))
          )
          (setq pts (reverse pts)
                n (length pts))
          (if (>= n 3)
            (progn
              (initget 6)
              (setq th (getreal (strcat "\nSchedule text height <" (rtos (getvar "TEXTSIZE") 2 2) ">: ")))
              (if (null th) (setq th (getvar "TEXTSIZE")))
              (setq tablePt (getpoint "\nPick upper-left point to place parcel boundary schedule: "))
              (if tablePt
                (progn
                  (setq areaSqm (vlax-curve-getArea obj)
                        rowsTbl (strcat "PARCEL BOUNDARY SCHEDULE\\PArea: "
                                        (rtos areaSqm 2 2) " sq.m | Perim: "
                                        (rtos (vlax-curve-getDistAtParam obj (vlax-curve-getEndParam obj)) 2 2)
                                        " m\\P-----------------------------------")
                        i 0)
                  (while (< i n)
                    (setq p1 (nth i pts)
                          p2 (nth (rem (1+ i) n) pts)
                          dist (distance (list (car p1) (cadr p1) 0.0) (list (car p2) (cadr p2) 0.0))
                          bStr (_prctbl-dms p1 p2)
                          labelPt (list (+ (car p1) (* 0.4 th)) (+ (cadr p1) (* 0.4 th)) 0.0))
                    (entmakex
                      (list
                        (cons 0 "TEXT")
                        (cons 10 labelPt)
                        (cons 40 th)
                        (cons 1 (strcat "P" (itoa (1+ i))))
                      )
                    )
                    (setq rowsTbl (strcat rowsTbl "\\P"
                                          "P" (itoa (1+ i)) " -> P" (itoa (1+ (rem (1+ i) n)))
                                          "  |  " bStr "  |  " (rtos dist 2 2) " m")
                          i (1+ i))
                  )
                  (entmakex
                    (list
                      (cons 0 "MTEXT")
                      (cons 100 "AcDbEntity")
                      (cons 100 "AcDbMText")
                      (cons 10 (list (car tablePt) (cadr tablePt) 0.0))
                      (cons 40 th)
                      (cons 71 1)
                      (cons 1 rowsTbl)
                    )
                  )
                  (princ (strcat "\nPRCTBL complete: labeled " (itoa n) " corners and placed boundary table."))
                )
              )
            )
            (princ "\nPolyline requires at least 3 vertices.")
          )
        )
        (princ "\nSelected object must be a closed LWPOLYLINE.")
      )
    )
    (princ "\nNo parcel selected.")
  )

  (setvar "CMDECHO" oldCmd)
  (vla-EndUndoMark doc)
  (princ)
)</code>
