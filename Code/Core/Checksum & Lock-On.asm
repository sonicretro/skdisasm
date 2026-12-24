	if ~~Sonic3_Alone
		lea	(RAM_start&$FFFFFF).l,a6
		moveq	#0,d7
		move.w	#bytesToLcnt(CrossResetRAM-RAM_start),d6

-
		move.l	d7,(a6)+
		dbf	d6,-

	if Sonic3_Complete
		moveq	#0,d1
		bra.s	SonicAndKnucklesStartup
	else
		move.b	#0,(SRAM_access_flag).l		; disable SRAM access
		lea	(SegaHeadersText).l,a1
		moveq	#1,d4	; test for both MEGA DRIVE and GENESIS

Test_SystemString:
		lea	(LockonHeader).l,a0
		moveq	#0,d3
		moveq	#$10-1,d2

.compareChars:
		move.b	(a1)+,d0
		cmp.b	(a0)+,d0
		beq.s	.matchingChar
		moveq	#1,d3

.matchingChar:
		dbf	d2,.compareChars
		tst.b	d3
		beq.s	DetermineWhichGame
		dbf	d4,Test_SystemString
		moveq	#-1,d1
		move.l	(SegaHeadersText).l,d0		; test to see if SEGA is at the locked on ROM's $100
		cmp.l	(LockonHeader).l,d0
		bne.w	SonicAndKnucklesStartup

DetermineWhichGame:
		lea	(LockonSerialsText).l,a1
		moveq	#3,d1	; 3 Sonic 2 headers, 1 Sonic 3 header

.compareSerials:
		lea	(LockonSerialNumber).l,a0
		moveq	#0,d3
		moveq	#$E-1,d2

.compareChars:
		move.b	(a1)+,d0
		cmp.b	(a0)+,d0
		beq.s	.matchingChar
		moveq	#1,d3

.matchingChar:
		dbf	d2,.compareChars
		tst.b	d3
		beq.s	S2orS3LockedOn
		dbf	d1,.compareSerials
		bra.s	BlueSpheresStartup
; ---------------------------------------------------------------------------

S2orS3LockedOn:
		tst.w	d1
		beq.w	SonicAndKnucklesStartup
		move.b	#1,(SRAM_access_flag).l
		jmp	($300000).l				; May be changed at a later date to become compatible with S2K disassembly
; ---------------------------------------------------------------------------
LockonSerialsText:
		dc.b "GM 00001051-00"	; Sonic 2 REV00/1/2
		dc.b "GM 00001051-01"
		dc.b "GM 00001051-02"
		dc.b "GM MK-1079 -00"	; Sonic 3
SegaHeadersText:
		dc.b "SEGA MEGA DRIVE "
		dc.b "SEGA GENESIS    "
; ---------------------------------------------------------------------------

BlueSpheresStartup:
		bsr.s	Test_Checksum
		move.b	d4,(Blue_spheres_header_flag).w
		bsr.w	Init_VDP
		bsr.w	SndDrvInit
		bsr.w	Init_Controllers
		move.b	#0,(Blue_spheres_menu_flag).w
		move.b	#GameMode_BlueSpheresTitle,(Game_mode).w
		bra.w	GameLoop
	endif

; ---------------------------------------------------------------------------
; Checksum testing subroutine
; The instructions to loop over the entire ROM and branch to the incorrect
; checksum routine have been NOPed out, so this is quite useless
; ---------------------------------------------------------------------------

; =============== S U B R O U T I N E =======================================


Test_Checksum:
	endif
		btst	#6,(HW_Expansion_Control).l
		beq.s	+
		cmpi.l	#Ref_Checksum_String,(Checksum_string).w
		beq.w	Test_Checksum_Done

+
	if Sonic3_Alone
		movea.l	#ErrorTrap,a0
		movea.l	#ROMEndLoc,a1
		move.l	(a1),d0
		moveq	#0,d1

ChecksumLoop:
		add.w	(a0)+,d1
		cmp.l	a0,d0
	    if 0
		bcc.w	ChecksumLoop
	    else
		nop
		nop
	    endif
		movea.l	#Checksum,a1
		cmp.w	(a1),d1
	    if 0
		bne.w	ChecksumError
	    else
		nop
		nop
	    endif
	else
		movea.l	#ErrorTrap,a6
		move.l	(ROMEndLoc).w,d6
		moveq	#0,d7

ChecksumLoop:
		add.w	(a6)+,d7
		cmp.l	a6,d6
	    if 0
		bcc.w	ChecksumLoop
	    else
		nop
		nop
	    endif
		cmp.w	(Checksum).w,d7
	    if 0
		bne.w	ChecksumError
	    else
		nop
		nop
	    endif
	endif
		lea	(CrossResetRAM).w,a6
		moveq	#0,d7
		move.w	#bytesToLcnt(CrossResetRAM_End-CrossResetRAM),d6

-
		move.l	d7,(a6)+
		dbf	d6,-	; clear RAM from $FFFE00 to $FFFFEF
	if Sonic3_Alone
		move.b	(HW_Version).l,d0
		andi.b	#$C0,d0
		move.b	d0,(Graphics_flags).w
	else
		move.b	(HW_Version).l,d6
		andi.b	#$C0,d6
		move.b	d6,(Graphics_flags).w
	endif
		move.l	#Ref_Checksum_String,(Checksum_string).w

Test_Checksum_Done:
	if Sonic3_Alone
		bsr.w	DetectPAL
		lea	(RAM_start&$FFFFFF).l,a6
		moveq	#0,d7
		move.w	#bytesToLcnt(CrossResetRAM-RAM_start),d6

loc3_716:
		move.l	d7,(a6)+
		dbf	d6,loc3_716
		bsr.w	Init_VDP
		bsr.w	SndDrvInit
		bsr.w	Init_Controllers
		jsr	(SRAM_Load).l
		move.b	#GameMode_SegaScreen,(Game_mode).w
	else
		rts
; End of function Test_Checksum

; ---------------------------------------------------------------------------

SonicAndKnucklesStartup:
		bsr.s	Test_Checksum
		move.w	d1,(SK_alone_flag).w
		bsr.w	DetectPAL
		bsr.w	Init_VDP
		bsr.w	SndDrvInit
		bsr.w	Init_Controllers
		jsr	(SRAM_Load).l
		move.b	#GameMode_SegaScreen,(Game_mode).w
	endif