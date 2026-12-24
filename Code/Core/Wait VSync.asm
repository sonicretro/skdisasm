; ---------------------------------------------------------------------------
; Called at the end of each frame to perform vertical synchronization
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================


Wait_VSync:
		move	#$2300,sr

.loop:
		tst.b	(V_int_routine).w
		bne.s	.loop	; wait until V-int's run
		rts
; End of function Wait_VSync