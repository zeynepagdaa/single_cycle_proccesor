`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 22:09:42
// Design Name: 
// Module Name: result_mux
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




module result_mux(
    input  logic [7:0] alu1_result,
    input  logic [7:0] alu2_result,
    input  logic [7:0] dmem_rdata,
    input  logic       alu1_z,
    input  logic       alu1_n,
    input  logic       alu2_z,
    input  logic       alu2_n,
    input  logic       alu_select,
    input  logic       mem_to_reg,
    output logic [7:0] wb_data,
    output logic       sel_z,
    output logic       sel_n
    );
    
    logic [7:0] alu_result;

    assign alu_result = alu_select ? alu2_result : alu1_result;
    assign wb_data    = mem_to_reg ? dmem_rdata  : alu_result;
    assign sel_z      = alu_select ? alu2_z      : alu1_z;
    assign sel_n      = alu_select ? alu2_n      : alu1_n;
    
endmodule
