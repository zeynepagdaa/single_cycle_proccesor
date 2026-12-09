`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 21:49:41
// Design Name: 
// Module Name: instr_memory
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




module instr_memory  #(
    parameter INIT_FILE = "all_instructions.hex"
) (
    input  logic [7:0]  addr,
    output logic [15:0] instr
    );
    
    logic [15:0] mem [0:255];

    initial begin
        for (int i = 0; i < 256; i++) begin
            mem[i] = 16'h0000;
        end
        $readmemh(INIT_FILE, mem);
    end

    assign instr = mem[addr];
endmodule
