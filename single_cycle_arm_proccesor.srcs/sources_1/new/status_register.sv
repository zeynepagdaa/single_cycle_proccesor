`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 22:00:12
// Design Name: 
// Module Name: status_register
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




module status_register(
    input  logic       clk,
    input  logic       reset,
    input  logic [1:0] flag_write,   
    input  logic       in_z,
    input  logic       in_n,
    input  logic       in_c,
    input  logic       in_v,
    output logic       flag_z,
    output logic       flag_n,
    output logic       flag_c,
    output logic       flag_v,
    output logic [3:0] debug_flags   
    );
    
    always_ff @(posedge clk or posedge reset) begin
        if (reset) begin
            flag_z <= 1'b0;
            flag_n <= 1'b0;
            flag_c <= 1'b0;
            flag_v <= 1'b0;
        end else begin
            if (flag_write[0]) begin
                flag_z <= in_z;
                flag_n <= in_n;
            end
            if (flag_write[1]) begin
                flag_c <= in_c;
                flag_v <= in_v;
            end
        end
    end

    assign debug_flags = {flag_v, flag_c, flag_n, flag_z};
endmodule
