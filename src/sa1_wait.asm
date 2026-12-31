pushpc
; Jump to SA-1 custom wait routine from SA-1 end of frame wait call
ORG $008A47
    JSL sa1_wait_for_snes
pullpc

; Only SA-1 can access its stack pointer, so save and restore it here

sa1_wait_for_snes:
    ; Wait for SNES to finish current routine then request next one
    BIT $300E
    BMI sa1_wait_for_snes
    STA $300C
    TXA
    ORA #$8000
    STA $300E

    TSC
    STA !sa1_stack_pointer      ; Save current SA-1 stack pointer

    JSR calculate_rng_tiles     ; Calculate RNG tiles while SNES waits for NMI

    .resume_wait:

        STZ $300A
        LDA #$0001
        STA $2209                   ; Send okay signal to the SNES

    .wait_for_snes:

        LDA !sa1_stack_pointer_restore      ; Restore requested?
        BEQ +
        LDA !sa1_stack_pointer_state        ; Load stack pointer from state
        TCS
        LDA #$0000
        STA !sa1_stack_pointer_restore      ; Clear restore flag
        +
        BIT $300A
        BMI .execute_sa1
        BIT $300E
        BMI .wait_for_snes
        STZ $2209
        RTL
    
    .execute_sa1:

        STZ $2209
        PHK
        PEA.w .resume_wait-1
        JML [$3008]
