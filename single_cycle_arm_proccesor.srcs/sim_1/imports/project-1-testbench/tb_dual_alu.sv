`timescale 1ns/1ps
module tb_dual_alu;
  logic clk=0, reset=1;
  logic [7:0] debug_pc;
  logic halted;
  logic [63:0] debug_registers; // r0 at [7:0], r7 at [63:56]
  logic [3:0] debug_flags;       // {V,C,N,Z}
  logic [7:0] debug_dmem0;
  logic debug_alu_select;
  // Required DUT interface; expose debug outputs from your top module.
  dual_alu_cpu dut (
    .clk(clk), .reset(reset), .debug_pc(debug_pc),
    .halted(halted), .debug_registers(debug_registers),
    .debug_flags(debug_flags), .debug_dmem0(debug_dmem0),
    .debug_alu_select(debug_alu_select)
  );
  // DUT must load all_instructions.hex into IMEM with $readmemh.
  logic [7:0] expected_pc [0:255];
  logic [7:0] expected_regs [0:7];
  int step_count=0;
  int failures=0;
  always #5 clk=~clk;
  initial begin
    $readmemh("expected_pc.hex", expected_pc);
    $readmemh("expected_registers.hex", expected_regs);
    repeat (3) @(negedge clk);
    reset=0;
    // Observe state BEFORE each rising edge: each instruction retires on posedge.
    for (int k=0; k<100; k++) begin
      #1; // sample after reset release or preceding falling edge, before next rising edge
      if (debug_pc !== expected_pc[k]) begin
        $error("PC mismatch step=%0d got=%02h expected=%02h",k,debug_pc,expected_pc[k]);
        failures++;
      end
      $display("step=%0d pc=%02h alu_select=%b flags=%b",k,debug_pc,debug_alu_select,debug_flags);
      if (halted) begin
        if (k != 21) begin $error("HALT at unexpected step %0d",k); failures++; end
        for (int i=0;i<8;i++) begin
          if (debug_registers[i*8 +: 8] !== expected_regs[i]) begin
            $error("r%0d got=%02h expected=%02h",i,debug_registers[i*8 +: 8],expected_regs[i]); failures++;
          end
        end
        if (debug_dmem0 !== 8'h08) begin $error("DMEM[0] expected 08"); failures++; end
        if (failures==0) $display("PASS: complete 19-instruction ISA integration test");
        else $fatal(1,"FAIL: %0d mismatches",failures);
        $finish;
      end
      @(negedge clk);
    end
    $fatal(1,"TIMEOUT: HALT not reached");
  end
endmodule
