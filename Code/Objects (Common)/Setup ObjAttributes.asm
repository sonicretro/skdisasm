
; =============== S U B R O U T I N E =======================================


SetUp_ObjAttributes:
		move.l	(a1)+,mappings(a0)		; Mappings location

SetUp_ObjAttributes2:
		move.w	(a1)+,art_tile(a0)		; VRAM offset

SetUp_ObjAttributes3:
		move.w	(a1)+,priority(a0)		; Priority
		move.b	(a1)+,width_pixels(a0)		; Width
		move.b	(a1)+,height_pixels(a0)		; Height
		move.b	(a1)+,mapping_frame(a0)		; Mappings frame
		move.b	(a1)+,collision_flags(a0)	; Collision Number
		bset	#2,render_flags(a0)		; Object uses world coordinates
		addq.b	#2,routine(a0)			; Increase routine counter
; locret3_529CE
locretK_8405E:
		; This is referenced several times elsewhere, whyyyyyyyy.
		rts
; End of function SetUp_ObjAttributes
