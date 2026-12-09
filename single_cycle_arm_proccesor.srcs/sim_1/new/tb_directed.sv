`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.12.2026 14:44:59
// Design Name: 
// Module Name: tb_directed
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module tb_directed;
    localparam BRANCH_FROM_PC_PLUS_1 = 1'b0;

    logic        clk = 1'b0;
    logic        reset = 1'b1;
    logic [7:0]  debug_pc;
    logic        halted;
    logic [63:0] debug_registers;
    logic [3:0]  debug_flags;      
    logic [7:0]  debug_dmem0;
    logic        debug_alu_select;

    int total_checks = 0;
    int failures     = 0;

    always #5 clk = ~clk;

    dual_alu_cpu dut (
        .clk              (clk),
        .reset            (reset),
        .debug_pc         (debug_pc),
        .halted           (halted),
        .debug_registers  (debug_registers),
        .debug_flags      (debug_flags),
        .debug_dmem0      (debug_dmem0),
        .debug_alu_select (debug_alu_select)
    );

    // -------------------------------------------------------------------------
    // Makine Kodu Olusturucu Fonksiyonlar (control_unit.sv ile birebir uyumlu)
    // -------------------------------------------------------------------------
    function automatic logic [15:0] enc_r(
        input logic [3:0] op,
        input logic [2:0] rd,
        input logic [2:0] ra,
        input logic [2:0] rb,
        input logic [2:0] fn
    );
        return {op, rd, ra, rb, fn};
    endfunction

    function automatic logic [15:0] enc_i(
        input logic [3:0] op,
        input logic [2:0] rd,
        input logic [2:0] ra,
        input int         imm
    );
        return {op, rd, ra, imm[5:0]};
    endfunction

    function automatic logic [15:0] enc_br(
        input logic [3:0] op,
        input logic [2:0] rd,
        input logic [2:0] ra,
        input int         curr_pc,
        input int         target_pc
    );
        int offset;
        offset = BRANCH_FROM_PC_PLUS_1 ? (target_pc - (curr_pc + 1)) : (target_pc - curr_pc);
        return {op, rd, ra, offset[5:0]};
    endfunction

    function automatic logic [15:0] enc_j(input logic [7:0] addr8);
        return {4'b0010, 4'b0000, addr8};
    endfunction

    function automatic logic [15:0] enc_halt();
        return 16'h3000;
    endfunction

    function automatic logic [7:0] get_reg(input int idx);
        return debug_registers[idx*8 +: 8];
    endfunction

    // -------------------------------------------------------------------------
    // Yardimci Test ve Dogrulama Gorevleri
    // -------------------------------------------------------------------------
    task automatic begin_suite(input string title);
        $display("\n================ %s ================", title);
        reset = 1'b1;
        @(negedge clk);
        for (int i = 0; i < 256; i++) begin
            dut.u_imem.mem[i] = enc_halt();
        end
    endtask

    task automatic release_reset();
        repeat (2) @(negedge clk);
        reset = 1'b0;
        #1;
    endtask

    task automatic step();
        @(negedge clk);
        #1;
    endtask

    task automatic check8(input string tag, input logic [7:0] got, input logic [7:0] exp);
        total_checks++;
        if (got !== exp) begin
            $error("[FAIL] %s: got=0x%02h expected=0x%02h", tag, got, exp);
            failures++;
        end
    endtask

    task automatic check4(input string tag, input logic [3:0] got, input logic [3:0] exp);
        total_checks++;
        if (got !== exp) begin
            $error("[FAIL] %s: got=%04b expected=%04b {V,C,N,Z}", tag, got, exp);
            failures++;
        end
    endtask

    task automatic check1(input string tag, input logic got, input logic exp);
        total_checks++;
        if (got !== exp) begin
            $error("[FAIL] %s: got=%b expected=%b", tag, got, exp);
            failures++;
        end
    endtask

    // -------------------------------------------------------------------------
    // TEST 1: Aritmetik Sinir Durumlari (ADDI, ADD, SUB - Overflow, Carry, Borrow)
    // -------------------------------------------------------------------------
    task automatic test_arithmetic_edges();
        begin_suite("TEST 1: Aritmetik Sinir Durumlari (ADDI, ADD, SUB)");

        dut.u_imem.mem[0]  = enc_i(4'b0100, 3'd1, 3'd0, -1);              // ADDI r1, r0, -1   -> 0xFF (N=1)
        dut.u_imem.mem[1]  = enc_i(4'b0100, 3'd2, 3'd1,  1);              // ADDI r2, r1, +1   -> 0x00 (C=1, Z=1)
        dut.u_imem.mem[2]  = enc_i(4'b0100, 3'd2, 3'd0, 31);              // ADDI r2, r0, 31   -> 0x1F
        dut.u_imem.mem[3]  = enc_r(4'b0000, 3'd2, 3'd2, 3'd2, 3'b000);    // ADD  r2, r2, r2   -> 0x3E
        dut.u_imem.mem[4]  = enc_r(4'b0000, 3'd2, 3'd2, 3'd2, 3'b000);    // ADD  r2, r2, r2   -> 0x7C
        dut.u_imem.mem[5]  = enc_i(4'b0100, 3'd2, 3'd2,  3);              // ADDI r2, r2, 3    -> 0x7F (+127)
        dut.u_imem.mem[6]  = enc_i(4'b0100, 3'd3, 3'd2,  1);              // ADDI r3, r2, 1    -> 0x80 (V=1, N=1)
        dut.u_imem.mem[7]  = enc_i(4'b0100, 3'd4, 3'd0,  1);              // ADDI r4, r0, 1    -> 0x01
        dut.u_imem.mem[8]  = enc_r(4'b0000, 3'd5, 3'd3, 3'd4, 3'b010);    // SUB  r5, r3, r4   -> 0x7F (V=1, C=1)
        dut.u_imem.mem[9]  = enc_r(4'b0000, 3'd6, 3'd4, 3'd5, 3'b010);    // SUB  r6, r4, r5   -> 0x82 (C=0 borrow, N=1)
        dut.u_imem.mem[10] = enc_r(4'b0000, 3'd7, 3'd4, 3'd4, 3'b010);    // SUB  r7, r4, r4   -> 0x00 (C=1 no borrow, Z=1)
        dut.u_imem.mem[11] = enc_halt();

        release_reset();

        check1("T1 alu_select ADDI", debug_alu_select, 1'b0);
        step(); 
        check8("T1 ADDI -1 -> r1",       get_reg(1),  8'hFF);
        check4("T1 ADDI -1 flags",       debug_flags, 4'b0010);

        step(); 
        check8("T1 0xFF+1 -> r2",        get_reg(2),  8'h00);
        check4("T1 0xFF+1 flags (C,Z)",  debug_flags, 4'b0101);

        repeat (4) step(); 
        check8("T1 build +127 -> r2",    get_reg(2),  8'h7F);
        check4("T1 +127 flags",          debug_flags, 4'b0000);

        step(); 
        check8("T1 +127+1 -> r3",        get_reg(3),  8'h80);
        check4("T1 pos overflow (V,N)",  debug_flags, 4'b1010);

        step(); 
        step(); 
        check8("T1 -128-1 -> r5",        get_reg(5),  8'h7F);
        check4("T1 neg overflow (V,C)",  debug_flags, 4'b1100);

        step(); 
        check8("T1 1-127 -> r6",         get_reg(6),  8'h82);
        check4("T1 SUB borrow (C=0,N)",  debug_flags, 4'b0010);

        step(); 
        check8("T1 1-1 -> r7",           get_reg(7),  8'h00);
        check4("T1 SUB zero (C=1,Z=1)",  debug_flags, 4'b0101);
        check1("T1 halted at PC=11",     halted,      1'b1);

        $display("TEST 1 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // TEST 2: r0 Yazma Korumasi ve r0 Hedefliyken Bayrak Guncellemesi
    // -------------------------------------------------------------------------
    task automatic test_r0_protection();
        begin_suite("TEST 2: r0 Korumasi ve Bayrak Guncellemesi");

        dut.u_imem.mem[0] = enc_i(4'b0100, 3'd1, 3'd0,  1);              // ADDI r1, r0, 1
        dut.u_imem.mem[1] = enc_i(4'b0100, 3'd2, 3'd0, -1);              // ADDI r2, r0, -1 (0xFF)
        dut.u_imem.mem[2] = enc_r(4'b0000, 3'd0, 3'd1, 3'd2, 3'b000);    // ADD  r0, r1, r2 -> r0=0, C=1,Z=1
        dut.u_imem.mem[3] = enc_i(4'b0100, 3'd0, 3'd0, 15);              // ADDI r0, r0, 15 -> r0=0, flags=0000
        dut.u_imem.mem[4] = enc_i(4'b0100, 3'd0, 3'd0, -5);              // ADDI r0, r0, -5 -> r0=0, N=1
        dut.u_imem.mem[5] = enc_r(4'b0000, 3'd0, 3'd0, 3'd0, 3'b111);    // NOT  r0, r0     -> r0=0, N=1 (ALU-2)
        dut.u_imem.mem[6] = enc_halt();

        release_reset();

        repeat (2) step(); 
        step(); 
        check8("T2 ADD r0 stays 0",      get_reg(0),  8'h00);
        check4("T2 ADD r0 updates C,Z",  debug_flags, 4'b0101);

        step(); 
        check8("T2 ADDI +15 r0 stays 0", get_reg(0),  8'h00);
        check4("T2 ADDI +15 clears flg", debug_flags, 4'b0000);

        step(); 
        check8("T2 ADDI -5 r0 stays 0",  get_reg(0),  8'h00);
        check4("T2 ADDI -5 sets N",      debug_flags, 4'b0010);

        check1("T2 NOT uses ALU-2",      debug_alu_select, 1'b1);
        step(); 
        check8("T2 NOT r0 stays 0",      get_reg(0),  8'h00);
        check4("T2 NOT r0 keeps N=1",    debug_flags, 4'b0010);

        $display("TEST 2 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // TEST 3: ALU-2 (SLL, SRL, SRA, AND, OR, XOR, NOT) + SLT ve C/V Korunmasi
    // -------------------------------------------------------------------------
    task automatic test_alu2_and_slt();
        begin_suite("TEST 3: ALU-2 Kaydirma/Mantik Uclari, SLT ve C/V Korunmasi");

        dut.u_imem.mem[0]  = enc_i(4'b0100, 3'd1, 3'd0, -32);            // r1 = 0xE0
        dut.u_imem.mem[1]  = enc_r(4'b0000, 3'd1, 3'd1, 3'd1, 3'b000);   // r1 = 0xC0
        dut.u_imem.mem[2]  = enc_r(4'b0000, 3'd1, 3'd1, 3'd1, 3'b000);   // r1 = 0x80 (-128)
        dut.u_imem.mem[3]  = enc_i(4'b0100, 3'd4, 3'd0,  7);             // r4 = 0x07 (shamt=7)
        dut.u_imem.mem[4]  = enc_i(4'b0100, 3'd5, 3'd0, 15);             // r5 = 0x0F (ust bitler!=0, b[2:0]=7)
        dut.u_imem.mem[5]  = enc_i(4'b0100, 3'd6, 3'd0,  8);             // r6 = 0x08 (ust bitler!=0, b[2:0]=0)
        dut.u_imem.mem[6]  = enc_r(4'b0000, 3'd2, 3'd1, 3'd1, 3'b000);   // r2 = 0x80+0x80=0x00 -> V=1,C=1,N=0,Z=1

        dut.u_imem.mem[7]  = enc_r(4'b0001, 3'd3, 3'd4, 3'd6, 3'b000);   // SLL r3, r4, r6 (0x07 << 0 = 0x07)
        dut.u_imem.mem[8]  = enc_r(4'b0001, 3'd3, 3'd4, 3'd4, 3'b000);   // SLL r3, r4, r4 (0x07 << 7 = 0x80)
        dut.u_imem.mem[9]  = enc_r(4'b0001, 3'd3, 3'd1, 3'd4, 3'b001);   // SRL r3, r1, r4 (0x80 >> 7 = 0x01)
        dut.u_imem.mem[10] = enc_r(4'b0001, 3'd3, 3'd1, 3'd5, 3'b010);   // SRA r3, r1, r5 (0x80 >>> 7 = 0xFF)
        dut.u_imem.mem[11] = enc_r(4'b0000, 3'd3, 3'd1, 3'd4, 3'b100);   // AND r3, r1, r4 (0x80 & 0x07 = 0x00)
        dut.u_imem.mem[12] = enc_r(4'b0000, 3'd3, 3'd1, 3'd4, 3'b101);   // OR  r3, r1, r4 (0x80 | 0x07 = 0x87)
        dut.u_imem.mem[13] = enc_r(4'b0000, 3'd3, 3'd3, 3'd1, 3'b110);   // XOR r3, r3, r1 (0x87 ^ 0x80 = 0x07)
        dut.u_imem.mem[14] = enc_r(4'b0000, 3'd3, 3'd1, 3'd0, 3'b111);   // NOT r3, r1     (~0x80 = 0x7F)
        dut.u_imem.mem[15] = enc_r(4'b0000, 3'd3, 3'd2, 3'd0, 3'b111);   // NOT r3, r2     (~0x00 = 0xFF)
        dut.u_imem.mem[16] = enc_r(4'b0001, 3'd3, 3'd1, 3'd4, 3'b011);   // SLT r3, r1, r4 (-128 < +7 -> 1)
        dut.u_imem.mem[17] = enc_r(4'b0001, 3'd3, 3'd4, 3'd1, 3'b011);   // SLT r3, r4, r1 (+7 < -128 -> 0)
        dut.u_imem.mem[18] = enc_r(4'b0001, 3'd3, 3'd1, 3'd1, 3'b011);   // SLT r3, r1, r1 (-128 < -128 -> 0)
        dut.u_imem.mem[19] = enc_halt();

        release_reset();

        repeat (7) step(); 
        check8("T3 setup r1=0x80",       get_reg(1),  8'h80);
        check4("T3 seed flags V=1,C=1",  debug_flags, 4'b1101);

        check1("T3 SLL alu_select=1",    debug_alu_select, 1'b1);
        step(); 
        check8("T3 SLL shamt=0 (b=8)",   get_reg(3),  8'h07);
        check4("T3 SLL0 keeps C,V",      debug_flags, 4'b1100);

        step(); 
        check8("T3 SLL shamt=7",         get_reg(3),  8'h80);
        check4("T3 SLL7 keeps C,V + N",  debug_flags, 4'b1110);

        check1("T3 SRL alu_select=1",    debug_alu_select, 1'b1);
        step(); 
        check8("T3 SRL 0x80>>7",         get_reg(3),  8'h01);
        check4("T3 SRL keeps C,V",       debug_flags, 4'b1100);

        check1("T3 SRA alu_select=1",    debug_alu_select, 1'b1);
        step(); 
        check8("T3 SRA 0x80>>>7 (b=15)", get_reg(3),  8'hFF);
        check4("T3 SRA keeps C,V + N",   debug_flags, 4'b1110);

        check1("T3 AND alu_select=1",    debug_alu_select, 1'b1);
        step(); 
        check8("T3 AND -> 0x00",         get_reg(3),  8'h00);
        check4("T3 AND keeps C,V + Z",   debug_flags, 4'b1101);

        step(); 
        check8("T3 OR -> 0x87",          get_reg(3),  8'h87);
        check4("T3 OR keeps C,V + N",    debug_flags, 4'b1110);

        step(); 
        check8("T3 XOR -> 0x07",         get_reg(3),  8'h07);
        check4("T3 XOR keeps C,V",       debug_flags, 4'b1100);

        step(); 
        check8("T3 NOT 0x80 -> 0x7F",    get_reg(3),  8'h7F);
        check4("T3 NOT keeps C,V",       debug_flags, 4'b1100);

        step(); 
        check8("T3 NOT 0x00 -> 0xFF",    get_reg(3),  8'hFF);
        check4("T3 NOT keeps C,V + N",   debug_flags, 4'b1110);

        check1("T3 SLT alu_select=0",    debug_alu_select, 1'b0);
        step(); 
        check8("T3 SLT -128<+7 -> 1",    get_reg(3),  8'h01);
        check4("T3 SLT1 keeps C,V",      debug_flags, 4'b1100);

        step(); 
        check8("T3 SLT +7<-128 -> 0",    get_reg(3),  8'h00);
        check4("T3 SLT0 keeps C,V + Z",  debug_flags, 4'b1101);

        step(); 
        check8("T3 SLT equal -> 0",      get_reg(3),  8'h00);
        check4("T3 SLTeq keeps C,V + Z", debug_flags, 4'b1101);

        $display("TEST 3 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // TEST 4: Bellek (SW, LW) Negatif Offset, r0 Hedefi ve Bayrak Korunmasi
    // -------------------------------------------------------------------------
    task automatic test_memory_and_flags();
        begin_suite("TEST 4: SW/LW Negatif Offset, r0 ve Bayrak Korunmasi");

        dut.u_imem.mem[0]  = enc_i(4'b0100, 3'd1, 3'd0,  10);            // r1 = 10 (base)
        dut.u_imem.mem[1]  = enc_i(4'b0100, 3'd3, 3'd0,  21);            // r3 = 0x15
        dut.u_imem.mem[2]  = enc_i(4'b0100, 3'd4, 3'd0, -32);            // r4 = 0xE0
        dut.u_imem.mem[3]  = enc_r(4'b0000, 3'd4, 3'd4, 3'd4, 3'b000);   // r4 = 0xC0
        dut.u_imem.mem[4]  = enc_r(4'b0000, 3'd4, 3'd4, 3'd4, 3'b000);   // r4 = 0x80
        dut.u_imem.mem[5]  = enc_r(4'b0000, 3'd5, 3'd4, 3'd4, 3'b000);   // r5 = 0x00, flags=1101
        dut.u_imem.mem[6]  = enc_i(4'b1111, 3'd3, 3'd1, -10);            // SW r3 -> DMEM[10-10=0]
        dut.u_imem.mem[7]  = enc_i(4'b1111, 3'd4, 3'd1,   5);            // SW r4 -> DMEM[15]
        dut.u_imem.mem[8]  = enc_i(4'b1011, 3'd6, 3'd1,   5);            // LW r6 <- DMEM[15] (0x80)
        dut.u_imem.mem[9]  = enc_i(4'b1011, 3'd7, 3'd1, -10);            // LW r7 <- DMEM[0]  (0x15)
        dut.u_imem.mem[10] = enc_i(4'b1011, 3'd0, 3'd1,   5);            // LW r0 <- DMEM[15] (r0=0 kalmali)
        dut.u_imem.mem[11] = enc_halt();

        release_reset();

        repeat (6) step(); 
        check4("T4 seed flags 1101",     debug_flags, 4'b1101);

        step(); 
        check8("T4 SW neg offset DMEM0", debug_dmem0, 8'h15);
        check4("T4 SW preserves flags",  debug_flags, 4'b1101);

        step(); 
        check4("T4 SW2 preserves flags", debug_flags, 4'b1101);

        step(); 
        check8("T4 LW pos offset -> r6", get_reg(6),  8'h80);
        check4("T4 LW preserves flags",  debug_flags, 4'b1101);

        step(); 
        check8("T4 LW neg offset -> r7", get_reg(7),  8'h15);
        check4("T4 LW2 preserves flags", debug_flags, 4'b1101);

        step(); 
        check8("T4 LW r0 stays 0",       get_reg(0),  8'h00);
        check4("T4 LWr0 preserves flg",  debug_flags, 4'b1101);

        $display("TEST 4 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // TEST 5: BEQ, BNE, BLT, BGE (Taken & Not-Taken, Isaretli), Geri Dallanma ve J
    // -------------------------------------------------------------------------
    task automatic test_branches_and_jump();
        begin_suite("TEST 5: Dallanmalar (Taken/Not-Taken), Geri Dongu ve Jump");

        dut.u_imem.mem[0]  = enc_i(4'b0100, 3'd1, 3'd0,  -1);            // r1 = 0xFF (-1)
        dut.u_imem.mem[1]  = enc_i(4'b0100, 3'd2, 3'd0,   1);            // r2 = 0x01 (+1)
        dut.u_imem.mem[2]  = enc_i(4'b0100, 3'd3, 3'd0,  -1);            // r3 = 0xFF (-1)
        dut.u_imem.mem[3]  = enc_i(4'b0100, 3'd4, 3'd0, -32);            // r4 = 0xE0
        dut.u_imem.mem[4]  = enc_r(4'b0000, 3'd4, 3'd4, 3'd4, 3'b000);   // r4 = 0xC0
        dut.u_imem.mem[5]  = enc_r(4'b0000, 3'd4, 3'd4, 3'd4, 3'b000);   // r4 = 0x80
        dut.u_imem.mem[6]  = enc_r(4'b0000, 3'd5, 3'd4, 3'd4, 3'b000);   // r5 = 0x00, flags=1101

        dut.u_imem.mem[7]  = enc_br(4'b1000, 3'd2, 3'd1,  7,  9);        // BEQ not-taken (Ra=-1, Rd=+1)
        dut.u_imem.mem[8]  = enc_br(4'b1000, 3'd3, 3'd1,  8, 10);        // BEQ taken     (Ra=-1, Rd=-1)
        dut.u_imem.mem[9]  = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK
        dut.u_imem.mem[10] = enc_br(4'b1001, 3'd3, 3'd1, 10, 12);        // BNE not-taken (Ra=-1, Rd=-1)
        dut.u_imem.mem[11] = enc_br(4'b1001, 3'd2, 3'd1, 11, 13);        // BNE taken     (Ra=-1, Rd=+1)
        dut.u_imem.mem[12] = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK
        dut.u_imem.mem[13] = enc_br(4'b1010, 3'd3, 3'd1, 13, 15);        // BLT not-taken (-1 < -1)
        dut.u_imem.mem[14] = enc_br(4'b1010, 3'd1, 3'd2, 14, 16);        // BLT not-taken (+1 < -1 signed)
        dut.u_imem.mem[15] = enc_br(4'b1010, 3'd2, 3'd1, 15, 17);        // BLT taken     (-1 < +1 signed)
        dut.u_imem.mem[16] = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK
        dut.u_imem.mem[17] = enc_br(4'b1100, 3'd2, 3'd1, 17, 19);        // BGE not-taken (-1 >= +1 signed)
        dut.u_imem.mem[18] = enc_br(4'b1100, 3'd3, 3'd1, 18, 20);        // BGE taken     (-1 >= -1)
        dut.u_imem.mem[19] = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK
        dut.u_imem.mem[20] = enc_br(4'b1100, 3'd1, 3'd2, 20, 22);        // BGE taken     (+1 >= -1 signed)
        dut.u_imem.mem[21] = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK
        dut.u_imem.mem[22] = enc_j(8'd24);                               // J 24
        dut.u_imem.mem[23] = enc_i (4'b0100, 3'd5, 3'd0, 31);            // TUZAK

        // 3 turluk geri dallanma dongusu (r6=3 -> 0, r7=0 -> 6)
        dut.u_imem.mem[24] = enc_i (4'b0100, 3'd6, 3'd0,  3);            // r6 = 3
        dut.u_imem.mem[25] = enc_i (4'b0100, 3'd7, 3'd0,  0);            // r7 = 0
        dut.u_imem.mem[26] = enc_i (4'b0100, 3'd7, 3'd7,  2);            // r7 += 2
        dut.u_imem.mem[27] = enc_i (4'b0100, 3'd6, 3'd6, -1);            // r6 -= 1
        dut.u_imem.mem[28] = enc_br(4'b1001, 3'd0, 3'd6, 28, 26);        // BNE r0, r6 -> 26 (negatif offset)
        dut.u_imem.mem[29] = enc_halt();

        release_reset();

        repeat (7) step(); 
        check8("T5 start branches PC=7", debug_pc, 8'd7);

        step(); check8("T5 BEQ not-taken -> PC=8",  debug_pc, 8'd8);
        step(); check8("T5 BEQ taken     -> PC=10", debug_pc, 8'd10);
        step(); check8("T5 BNE not-taken -> PC=11", debug_pc, 8'd11);
        step(); check8("T5 BNE taken     -> PC=13", debug_pc, 8'd13);
        step(); check8("T5 BLT eq NT     -> PC=14", debug_pc, 8'd14);
        step(); check8("T5 BLT +1<-1 NT  -> PC=15", debug_pc, 8'd15);
        step(); check8("T5 BLT -1<+1 T   -> PC=17", debug_pc, 8'd17);
        step(); check8("T5 BGE -1>=+1 NT -> PC=18", debug_pc, 8'd18);
        step(); check8("T5 BGE eq T      -> PC=20", debug_pc, 8'd20);
        step(); check8("T5 BGE +1>=-1 T  -> PC=22", debug_pc, 8'd22);
        step(); check8("T5 J 24          -> PC=24", debug_pc, 8'd24);

        check8("T5 no traps hit (r5=0)", get_reg(5),  8'h00);
        check4("T5 br+J preserve flags", debug_flags, 4'b1101);

        // Donguyu HALT'a kadar calistir (2 + 3*3 = 11 adim)
        repeat (11) step();
        check8("T5 loop end PC=29",      debug_pc,   8'd29);
        check1("T5 loop halted",         halted,     1'b1);
        check8("T5 loop r6=0",           get_reg(6), 8'd0);
        check8("T5 loop r7=6",           get_reg(7), 8'd6);

        $display("TEST 5 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // TEST 6: Tanimsiz Opcode/Func (Guvenli NOP) ve HALT Donma (Freeze)
    // -------------------------------------------------------------------------
    task automatic test_undef_and_halt_freeze();
        begin_suite("TEST 6: Tanimsiz Opcode/Func ve HALT Donma Kontrolu");

        dut.u_imem.mem[0] = enc_i(4'b0100, 3'd1, 3'd0, 12);              // r1 = 0x0C
        dut.u_imem.mem[1] = enc_i(4'b1111, 3'd1, 3'd0,  0);              // DMEM[0] = 0x0C
        dut.u_imem.mem[2] = enc_i(4'b0100, 3'd2, 3'd0, -1);              // r2 = 0xFF, flags=0010
        dut.u_imem.mem[3] = 16'h5123;                                    // Tanimsiz opcode 4'b0101
        dut.u_imem.mem[4] = 16'h0121;                                    // Opcode 0000, tanimsiz func 3'b001
        dut.u_imem.mem[5] = enc_halt();                                  // HALT
        dut.u_imem.mem[6] = enc_i(4'b0100, 3'd1, 3'd0, 31);              // Asla calismamali

        release_reset();

        repeat (3) step(); 
        step(); 
        check8("T6 undef op PC=4",       debug_pc,    8'd4);
        check8("T6 undef op r1 intact",  get_reg(1),  8'h0C);
        check8("T6 undef op r2 intact",  get_reg(2),  8'hFF);
        check4("T6 undef op flg intact", debug_flags, 4'b0010);

        step(); 
        check8("T6 undef fn PC=5",       debug_pc,    8'd5);
        check1("T6 halted=1 at PC=5",    halted,      1'b1);

        // HALT sonrasi 5 ekstra saat vurusunda durum tamamen donuk kalmali
        for (int c = 0; c < 5; c++) begin
            step();
            check8("T6 HALT freeze PC",    debug_pc,    8'd5);
            check1("T6 HALT freeze sig",   halted,      1'b1);
            check8("T6 HALT freeze r1",    get_reg(1),  8'h0C);
            check8("T6 HALT freeze DMEM0", debug_dmem0, 8'h0C);
            check4("T6 HALT freeze flags", debug_flags, 4'b0010);
        end

        $display("TEST 6 tamamlandi.");
    endtask

    // -------------------------------------------------------------------------
    // Ana Test Akisi
    // -------------------------------------------------------------------------
    initial begin
        test_arithmetic_edges();
        test_r0_protection();
        test_alu2_and_slt();
        test_memory_and_flags();
        test_branches_and_jump();
        test_undef_and_halt_freeze();

        $display("\n====================================================");
        if (failures == 0) begin
            $display("PASS: Tum 6 yonlendirilmis test paketi (%0d kontrol) 0 hata ile gecti.", total_checks);
        end else begin
            $fatal(1, "FAIL: %0d / %0d kontrolde hata bulundu.", failures, total_checks);
        end
        $display("====================================================\n");
        $finish;
    end
    
endmodule
