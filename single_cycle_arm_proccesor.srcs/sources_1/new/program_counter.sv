`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 21:44:30
// Design Name: 
// Module Name: program_counter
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



module program_counter(
    input  logic       clk,
    input  logic       reset,
    input  logic       halt,
    input  logic       branch_taken,
    input  logic       jump,
    input  logic [5:0] imm6,
    input  logic [7:0] addr8,
    output logic [7:0] pc_out
    );
    
    logic [7:0] imm6_ext;
    logic [7:0] pc_next;

    assign imm6_ext = {{2{imm6[5]}}, imm6};
    
    
    always_comb begin
        if (halt) begin
            pc_next = pc_out;
        end else if (jump) begin
            pc_next = pc_out + addr8;
        end else if (branch_taken) begin
            pc_next = pc_out + imm6_ext;
        end else begin
            pc_next = pc_out + 8'd1;
            
        end
    end

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            pc_out <= 8'h00;
        end else begin
            pc_out <= pc_next;
        end
    end
endmodule
