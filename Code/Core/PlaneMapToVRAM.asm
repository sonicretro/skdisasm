; ---------------------------------------------------------------------------
; Copies a plane map to a plane PNT
; Inputs:
; a1 = map address
; d0 = VDP command to write to the PNT
; d1 = number of cells in a row - 1
; d2 = number of cell rows - 1
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================


Plane_Map_To_VRAM:
		lea	(VDP_data_port).l,a6
		move.l	#$80<<16,d4	; row increment value

-
		move.l	d0,VDP_control_port-VDP_data_port(a6)
		move.w	d1,d3

-
		move.w	(a1)+,(a6)
		dbf	d3,-	; copy one row
		add.l	d4,d0	; move onto next row
		dbf	d2,--	; and copy it
		rts
; End of function Plane_Map_To_VRAM

; ---------------------------------------------------------------------------
; Copies a plane map to a plane PNT, used for a 128-cell wide plane
; Inputs:
; a1 = map address
; d0 = VDP command to write to the PNT
; d1 = number of cells in a row - 1
; d2 = number of cell rows - 1
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================


Plane_Map_To_VRAM_2:
		lea	(VDP_data_port).l,a6
		move.l	#$100<<16,d4	; row increment value

-
		move.l	d0,VDP_control_port-VDP_data_port(a6)
		move.w	d1,d3

-
		move.w	(a1)+,(a6)
		dbf	d3,-	; copy one row
		add.l	d4,d0	; move onto next row
		dbf	d2,--	; and copy it
		rts
; End of function Plane_Map_To_VRAM_2