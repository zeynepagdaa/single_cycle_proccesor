`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02.12.2026 22:05:18
// Design Name: 
// Module Name: control_unit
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




module control_unit(
    input  logic [3:0] opcode,
    input  logic [2:0] func,
    output logic       reg_write,
    output logic       mem_write,
    output logic       mem_to_reg,
    output logic       alu_src,      
    output logic       reg_rd_src,   
    output logic [1:0] alu1_ctrl,    
    output logic [2:0] alu2_ctrl,
    output logic       alu_select,   
    output logic       branch,
    output logic [1:0] branch_type,  
    output logic       jump,
    output logic [1:0] flag_write,   
    output logic       halt
    );
    
    always_comb begin
        
        reg_write   = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        alu_src     = 1'b0;
        reg_rd_src  = 1'b0;
        alu1_ctrl   = 2'b00;
        alu2_ctrl   = 3'b000;
        alu_select  = 1'b0;
        branch      = 1'b0;
        branch_type = 2'b00;
        jump        = 1'b0;
        flag_write  = 2'b00;
        halt        = 1'b0;

        case (opcode)
            4'b0000: begin
                case (func)
                    3'b000: begin // ADD (ALU-1)
                        reg_write  = 1'b1;
                        alu1_ctrl  = 2'b00;
                        flag_write = 2'b11;
                    end
                    3'b010: begin // SUB (ALU-1)
                        reg_write  = 1'b1;
                        alu1_ctrl  = 2'b01;
                        flag_write = 2'b11;
                    end
                    3'b100: begin // AND (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b100;
                        flag_write = 2'b01;
                    end
                    3'b101: begin // OR (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b101;
                        flag_write = 2'b01;
                    end
                    3'b110: begin // XOR (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b110;
                        flag_write = 2'b01;
                    end
                    3'b111: begin // NOT (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b111;
                        flag_write = 2'b01;
                    end
                    default: ; 
                endcase
            end

            4'b0001: begin
                case (func)
                    3'b000: begin // SLL (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b000;
                        flag_write = 2'b01;
                    end
                    3'b001: begin // SRL (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b001;
                        flag_write = 2'b01;
                    end
                    3'b010: begin // SRA (ALU-2)
                        reg_write  = 1'b1;
                        alu_select = 1'b1;
                        alu2_ctrl  = 3'b010;
                        flag_write = 2'b01;
                    end
                    3'b011: begin // SLT (ALU-1, C/V korunur)
                        reg_write  = 1'b1;
                        alu1_ctrl  = 2'b10;
                        flag_write = 2'b01;
                    end
                    default: ; 
                endcase
            end

            4'b0100: begin // ADDI (ALU-1)
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                alu1_ctrl  = 2'b00;
                flag_write = 2'b11;
            end

            4'b1011: begin // ALU-1 adres hesaplar, bayraklar korunur
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                alu1_ctrl  = 2'b00;
            end

            4'b1111: begin // ALU-1 adres hesaplar, bayraklar korunur
                mem_write  = 1'b1;
                alu_src    = 1'b1;
                reg_rd_src = 1'b1;
                alu1_ctrl  = 2'b00;
            end

            4'b1000: begin // BEQ 
                branch      = 1'b1;
                branch_type = 2'b00;
                reg_rd_src  = 1'b1;
                alu1_ctrl   = 2'b01;
            end

            4'b1001: begin // BNE 
                branch      = 1'b1;
                branch_type = 2'b01;
                reg_rd_src  = 1'b1;
                alu1_ctrl   = 2'b01;
            end

            4'b1010: begin 
                branch      = 1'b1;
                branch_type = 2'b10;
                reg_rd_src  = 1'b1;
                alu1_ctrl   = 2'b10;
            end

            4'b1100: begin 
                branch      = 1'b1;
                branch_type = 2'b11;
                reg_rd_src  = 1'b1;
                alu1_ctrl   = 2'b10;
            end

            4'b0010: begin 
                jump = 1'b1;
            end

            4'b0011: begin 
                halt = 1'b1;
            end

            default: ; 
        endcase
    end
    
endmodule
