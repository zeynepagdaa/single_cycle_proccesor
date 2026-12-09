`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 21:31:51
// Design Name: 
// Module Name: alu2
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




module alu2 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [2:0] alu2_ctrl,
    output logic [7:0] result,
    output logic       flag_n,
    output logic       flag_z
);

    logic [2:0]        shamt;
    logic signed [7:0] sra_res;

    always_comb begin
        shamt   = b[2:0];
        sra_res = $signed(a) >>> shamt;

        case (alu2_ctrl)
            3'b000:  result = a << shamt;   // SLL
            3'b001:  result = a >> shamt;   // SRL
            3'b010:  result = sra_res;      // SRA
            3'b100:  result = a & b;        // AND
            3'b101:  result = a | b;        // OR
            3'b110:  result = a ^ b;        // XOR
            3'b111:  result = ~a;           // NOT 
            default: result = 8'h00;        
        endcase

        flag_n = result[7];
        flag_z = (result == 8'h00);
    end

endmodule
