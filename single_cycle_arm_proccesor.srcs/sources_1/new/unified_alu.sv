`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05.12.2026 22:03:33
// Design Name: 
// Module Name: unified_alu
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

`timescale 1ns / 1ps

module unified_alu (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [3:0] alu_ctrl,
    output logic [7:0] result,
    output logic       flag_n,
    output logic       flag_z,
    output logic       flag_c,
    output logic       flag_v
);

    logic [8:0] add_res;
    logic [8:0] sub_res;

    always_comb begin
        add_res = 9'd0;
        sub_res = 9'd0;
        result  = 8'h00;
        flag_c  = 1'b0;
        flag_v  = 1'b0;

        case (alu_ctrl)
            4'b0000: begin // ADD
                add_res = {1'b0, a} + {1'b0, b};
                result  = add_res[7:0];
                flag_c  = add_res[8];
                flag_v  = (a[7] == b[7]) && (result[7] != a[7]);
            end
            4'b0001: begin // SUB
                sub_res = {1'b0, a} - {1'b0, b};
                result  = sub_res[7:0];
                flag_c  = sub_res[8]; // alu1.sv içindeki çýkarma C kuralýyla ayný tut
                flag_v  = (a[7] != b[7]) && (result[7] != a[7]);
            end
            4'b0010: result = ($signed(a) < $signed(b)) ? 8'h01 : 8'h00; // SLT
            4'b1000: result = a << b[2:0];                               // SLL
            4'b1001: result = a >> b[2:0];                               // SRL
            4'b1010: result = $signed(a) >>> b[2:0];                     // SRA
            4'b1100: result = a & b;                                     // AND
            4'b1101: result = a | b;                                     // OR
            4'b1110: result = a ^ b;                                     // XOR
            4'b1111: result = ~a;                                        // NOT
            default: result = 8'h00;
        endcase

        flag_n = result[7];
        flag_z = (result == 8'h00);
    end

endmodule