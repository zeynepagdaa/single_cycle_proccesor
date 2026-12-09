`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 21:41:43
// Design Name: 
// Module Name: register_file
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




module register_file(
    input  logic        clk,
    input  logic        reset,
    input  logic        we,
    input  logic [2:0]  raddr1,
    input  logic [2:0]  raddr2,
    input  logic [2:0]  waddr,
    input  logic [7:0]  wdata,
    output logic [7:0]  rdata1,
    output logic [7:0]  rdata2,
    output logic [63:0] debug_registers
    );
    
    logic [7:0] regs [0:7];

    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            for (int i = 0; i < 8; i++) begin
                regs[i] <= 8'h00;
            end
        end else if (we && (waddr != 3'd0)) begin
            regs[waddr] <= wdata;
        end
    end

    assign rdata1 = (raddr1 == 3'd0) ? 8'h00 : regs[raddr1];
    assign rdata2 = (raddr2 == 3'd0) ? 8'h00 : regs[raddr2];

    assign debug_registers = {
        regs[7], regs[6], regs[5], regs[4],
        regs[3], regs[2], regs[1], 8'h00
    };
endmodule
