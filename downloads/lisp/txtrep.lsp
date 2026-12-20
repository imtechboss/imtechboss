<code id="lispCodeBlock">;;; ==========================================================================
;;; TXTREP.LSP — Batch Find & Replace Across TEXT and MTEXT Objects
;;; Command : TXTREP
;;; Author  : Binod Bhatt (imtechboss.com/autocad-lisp/text-find-replace-lisp/)
;;; ==========================================================================
(vl-load-com)

(defun _txtrep-subst-all (new old str / pos inc lenOld)
  (setq lenOld (strlen old) pos 0 inc 0)
  (while (setq pos (vl-string-search old str pos))
    (setq str (strcat (substr str 1 pos) new (substr str (+ pos 1 lenOld)))
          pos (+ pos (strlen new))
          inc (1+ inc))
  )
  (list str inc)
)

(defun _txtrep-subst-ci (new old str / lowOld pos out lenOld idx)
  (setq lowOld (strcase old T)
        lenOld (strlen old)
        out ""
        pos 0)
  (while (setq idx (vl-string-search lowOld (strcase str T)))
    (setq out (strcat out (substr str 1 idx) new)
          str (substr str (+ idx 1 lenOld)))
    (setq pos (1+ pos))
  )
  (list (strcat out str) pos)
)

(defun c:TXTREP ( / *error* doc oldCmd findStr repStr caseOpt ss i ent obj curTxt res newTxt totalMods)
  (defun *error* (msg)
    (if oldCmd (setvar "CMDECHO" oldCmd))
    (if doc (vla-EndUndoMark doc))
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*QUIT*,*EXIT*")))
      (princ (strcat "\nTXTREP Error: " msg))
    )
    (princ)
  )

  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object)))
  (vla-StartUndoMark doc)
  (setq oldCmd (getvar "CMDECHO"))
  (setvar "CMDECHO" 0)

  (setq findStr (getstring T "\nFind text string: "))
  (if (and findStr (/= findStr ""))
    (progn
      (setq repStr (getstring T "\nReplace with string: "))
      (initget "Yes No")
      (setq caseOpt (getkword "\nMatch case? [Yes/No] <No>: "))
      (if (null caseOpt) (setq caseOpt "No"))

      (princ "\nSelect TEXT / MTEXT entities to update: ")
      (setq ss (ssget '((0 . "TEXT,MTEXT"))))
      (if ss
        (progn
          (setq i 0 totalMods 0)
          (while (< i (sslength ss))
            (setq ent (ssname ss i)
                  obj (vlax-ename->vla-object ent)
                  curTxt (vla-get-TextString obj)
                  res (if (= caseOpt "Yes")
                        (_txtrep-subst-all repStr findStr curTxt)
                        (_txtrep-subst-ci repStr findStr curTxt)
                      )
                  newTxt (car res))
            (if (> (cadr res) 0)
              (progn
                (vla-put-TextString obj newTxt)
                (setq totalMods (+ totalMods (cadr res)))
              )
            )
            (setq i (1+ i))
          )
          (princ (strcat "\nTXTREP complete: updated " (itoa totalMods) " match(es)."))
        )
        (princ "\nNo TEXT or MTEXT entities selected.")
      )
    )
    (princ "\nSearch string cannot be empty.")
  )

  (setvar "CMDECHO" oldCmd)
  (vla-EndUndoMark doc)
  (princ)
)</code>
