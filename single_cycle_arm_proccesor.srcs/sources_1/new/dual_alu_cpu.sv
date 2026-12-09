//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 22:12:43
// Design Name: 
// Module Name: dual_alu_cpu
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

`timescale 1ns/ 1ps


module dual_alu_cpu(
    input  logic        clk,
    input  logic        reset,
    output logic [7:0]  debug_pc,
    output logic        halted,
    output logic [63:0] debug_registers,
    output logic [3:0]  debug_flags,
    output logic [7:0]  debug_dmem0,
    output logic        debug_alu_select
    );
    
    logic [7:0]  pc_out;
    logic [15:0] instr;

    logic [3:0]  opcode;
    logic [2:0]  rd;
    logic [2:0]  ra;
    logic [2:0]  rb;
    logic [2:0]  func;
    logic [5:0]  imm6;
    logic [7:0]  addr8;
    logic [7:0]  imm6_ext;

    // Kontrol Sinyalleri
    logic        reg_write;
    logic        mem_write;
    logic        mem_to_reg;
    logic        alu_src;
    logic        reg_rd_src;
    logic [1:0]  alu1_ctrl;
    logic [2:0]  alu2_ctrl;
    logic        alu_select;
    logic        branch;
    logic [1:0]  branch_type;
    logic        jump;
    logic [1:0]  flag_write;
    logic        halt_ctrl;

    // Veri Yolu Sinyalleri
    logic [2:0]  raddr2;
    logic [7:0]  rdata1;
    logic [7:0]  rdata2;
    logic [7:0]  alu1_b;
    logic [7:0]  alu1_result;
    logic [7:0]  alu2_result;
    logic [7:0]  dmem_rdata;
    logic [7:0]  wb_data;

    // Bayrak ve Dallanma Sinyalleri
    logic        alu1_n, alu1_z, alu1_c, alu1_v;
    logic        alu2_n, alu2_z;
    logic        sel_z, sel_n;
    logic        flag_z, flag_n, flag_c, flag_v;
    logic        branch_cond;
    logic        branch_taken;

    // Komut Alanlarýný Ayrýþtýrma
    assign opcode   = instr[15:12];
    assign rd       = instr[11:9];
    assign ra       = instr[8:6];
    assign rb       = instr[5:3];
    assign func     = instr[2:0];
    assign imm6     = instr[5:0];
    assign addr8    = instr[7:0];
    assign imm6_ext = {{2{imm6[5]}}, imm6};

    // Ýkinci Okuma Portu ve ALU-1 B Giriþi Seçimi
    assign raddr2 = reg_rd_src ? rd : rb;
    assign alu1_b = alu_src    ? imm6_ext : rdata2;

    // Dallanma Kararý 
    always_comb begin
        case (branch_type)
            2'b00:   branch_cond = alu1_z;          
            2'b01:   branch_cond = ~alu1_z;         
            2'b10:   branch_cond = alu1_result[0];  
            2'b11:   branch_cond = ~alu1_result[0]; 
            default: branch_cond = 1'b0;
        endcase
    end

    assign branch_taken = branch & branch_cond;

  
    program_counter u_pc (
        .clk          (clk),
        .reset        (reset),
        .halt         (halt_ctrl),
        .branch_taken (branch_taken),
        .jump         (jump),
        .imm6         (imm6),
        .addr8        (addr8),
        .pc_out       (pc_out)
    );

    instr_memory u_imem (
        .addr  (pc_out),
        .instr (instr)
    );

    control_unit u_control_unit (
        .opcode      (opcode),
        .func        (func),
        .reg_write   (reg_write),
        .mem_write   (mem_write),
        .mem_to_reg  (mem_to_reg),
        .alu_src     (alu_src),
        .reg_rd_src  (reg_rd_src),
        .alu1_ctrl   (alu1_ctrl),
        .alu2_ctrl   (alu2_ctrl),
        .alu_select  (alu_select),
        .branch      (branch),
        .branch_type (branch_type),
        .jump        (jump),
        .flag_write  (flag_write),
        .halt        (halt_ctrl)
    );

    register_file u_reg_file (
        .clk             (clk),
        .reset           (reset),
        .we              (reg_write),
        .raddr1          (ra),
        .raddr2          (raddr2),
        .waddr           (rd),
        .wdata           (wb_data),
        .rdata1          (rdata1),
        .rdata2          (rdata2),
        .debug_registers (debug_registers)
    );

    alu1 u_alu1 (
        .a         (rdata1),
        .b         (alu1_b),
        .alu1_ctrl (alu1_ctrl),
        .result    (alu1_result),
        .flag_n    (alu1_n),
        .flag_z    (alu1_z),
        .flag_c    (alu1_c),
        .flag_v    (alu1_v)
    );

    alu2 u_alu2 (
        .a         (rdata1),
        .b         (rdata2),
        .alu2_ctrl (alu2_ctrl),
        .result    (alu2_result),
        .flag_n    (alu2_n),
        .flag_z    (alu2_z)
    );

    data_memory u_dmem (
        .clk         (clk),
        .reset       (reset),
        .we          (mem_write),
        .addr        (alu1_result),
        .wdata       (rdata2),
        .rdata       (dmem_rdata),
        .debug_datamem0 (debug_dmem0)
    );

    result_mux u_result_mux (
        .alu1_result (alu1_result),
        .alu2_result (alu2_result),
        .dmem_rdata  (dmem_rdata),
        .alu1_z      (alu1_z),
        .alu1_n      (alu1_n),
        .alu2_z      (alu2_z),
        .alu2_n      (alu2_n),
        .alu_select  (alu_select),
        .mem_to_reg  (mem_to_reg),
        .wb_data     (wb_data),
        .sel_z       (sel_z),
        .sel_n       (sel_n)
    );

    status_register u_status_reg (
        .clk         (clk),
        .reset       (reset),
        .flag_write  (flag_write),
        .in_z        (sel_z),
        .in_n        (sel_n),
        .in_c        (alu1_c),
        .in_v        (alu1_v),
        .flag_z      (flag_z),
        .flag_n      (flag_n),
        .flag_c      (flag_c),
        .flag_v      (flag_v),
        .debug_flags (debug_flags)
    );

   
    assign debug_pc         = pc_out;
    assign halted           = halt_ctrl;
    assign debug_alu_select = alu_select;
endmodule
