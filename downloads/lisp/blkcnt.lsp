<code id="lispCodeBlock">;;; ==========================================================================
;;; BLKCNT.LSP — Dynamic-Aware Block Counter with Optional Sheet Schedule
;;; Command : BLKCNT
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/block-counter-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun c:BLKCNT ( / *error* oldCmd ss i ent obj blkName entry counts totalCount insPt noteStr th)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nBLKCNT Error: " msg))
    )
    (princ)
  )

  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (princ "\nSelect blocks to count (or window entire plan): ")
  (setq ss (ssget '((0 . "INSERT"))))

  (if ss
    (progn
      (setq counts nil totalCount (sslength ss) i 0)
      (while (< i totalCount)
        (setq ent (ssname ss i)
              obj (vlax-ename->vla-object ent))
        (setq blkName
          (if (vlax-property-available-p obj 'EffectiveName)
            (vla-get-EffectiveName obj)
            (cdr (assoc 2 (entget ent)))
          )
        )
        (setq entry (assoc blkName counts))
        (if entry
          (setq counts (subst (cons blkName (1+ (cdr entry))) entry counts))
          (setq counts (cons (cons blkName 1) counts))
        )
        (setq i (1+ i))
      )

      (setq counts (vl-sort counts '(lambda (a b) (< (car a) (car b)))))
      (princ "\n--- BLKCNT BLOCK SCHEDULE ---")
      (setq noteStr "BLOCK COUNT SCHEDULE")
      (foreach item counts
        (princ (strcat "\n  " (car item) " : " (itoa (cdr item))))
        (setq noteStr (strcat noteStr "\\P" (car item) " : " (itoa (cdr item))))
      )
      (princ (strcat "\nTOTAL BLOCKS COUNTED: " (itoa totalCount)))
      (setq noteStr (strcat noteStr "\\PTOTAL : " (itoa totalCount)))

      (setq insPt (getpoint "\nPick point to place MTEXT schedule [Enter to skip]: "))
      (if insPt
        (progn
          (setq th (getvar "TEXTSIZE"))
          (entmakex
            (list
              (cons 0 "MTEXT")
              (cons 100 "AcDbEntity")
              (cons 100 "AcDbMText")
              (cons 10 (trans insPt 1 0))
              (cons 40 th)
              (cons 1 noteStr)
            )
          )
        )
      )
    )
    (princ "\nNo block inserts selected.")
  )

  (setvar "CMDECHO" oldCmd)
  (princ)
)</code>
