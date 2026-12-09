`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01.12.2026 14:33:26
// Design Name: 
// Module Name: alu1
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


module alu1 (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [1:0] alu1_ctrl, 
    output logic [7:0] result,
    output logic       flag_z,    
    output logic       flag_n,    
    output logic       flag_c,    
    output logic       flag_v     
);
    logic [8:0] sum_ext;
    logic [7:0] b_eff;
    logic       cin;

    always_comb begin
        
        result = 8'd0;
        flag_c = 1'b0;
        flag_v = 1'b0;
        b_eff  = b;
        cin    = 1'b0;
        sum_ext = 9'd0;

        case (alu1_ctrl)
            2'b00: begin // ADD, ADDI, LW/SW adres hesabi
                sum_ext = {1'b0, a} + {1'b0, b};
                result  = sum_ext[7:0];
                flag_c  = sum_ext[8];
                flag_v  = (a[7] == b[7]) && (result[7] != a[7]);
            end

            2'b01: begin // SUB ve branch karsilastirmasi
                b_eff   = ~b;
                cin     = 1'b1;
                sum_ext = {1'b0, a} + {1'b0, b_eff} + {8'd0, cin};
                result  = sum_ext[7:0];
                flag_c  = sum_ext[8]; // 1: no borrow, 0: borrow
                flag_v  = (a[7] != b[7]) && (result[7] != a[7]);
            end

            2'b10: begin // Signed SLT
                result = ($signed(a) < $signed(b)) ? 8'd1 : 8'd0;
            end

            default: begin
                result = 8'd0;
            end
        endcase

        flag_z = (result == 8'd0);
        flag_n = result[7];
    end
endmodule
