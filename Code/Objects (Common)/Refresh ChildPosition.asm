
; =============== S U B R O U T I N E =======================================


Refresh_ChildPosition:
		movea.w	parent3(a0),a1
		move.w	x_pos(a1),d0
		move.b	child_dx(a0),d1
		ext.w	d1
		add.w	d1,d0
		move.w	d0,x_pos(a0)
		move.w	y_pos(a1),d0
		move.b	child_dy(a0),d1
		ext.w	d1
		add.w	d1,d0
		move.w	d0,y_pos(a0)
		rts
; End of function Refresh_ChildPosition


; =============== S U B R O U T I N E =======================================


Refresh_ChildPositionAdjusted:
		movea.w	parent3(a0),a1
		move.w	x_pos(a1),d0
		move.b	child_dx(a0),d1
		ext.w	d1
		bclr	#0,render_flags(a0)
		btst	#0,render_flags(a1)
		beq.s	locK_843D2
		neg.w	d1
		bset	#0,render_flags(a0)
; loc3_52C96:
locK_843D2:
		add.w	d1,d0
		move.w	d0,x_pos(a0)
		move.w	y_pos(a1),d0
		move.b	child_dy(a0),d1
		ext.w	d1
		bclr	#1,render_flags(a0)
		btst	#1,render_flags(a1)
		beq.s	locK_843F8
		neg.w	d1
		bset	#1,render_flags(a0)
; loc3_52CBC:
locK_843F8:
		add.w	d1,d0
		move.w	d0,y_pos(a0)
		rts
; End of function Refresh_ChildPositionAdjusted
