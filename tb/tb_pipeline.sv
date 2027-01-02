`timescale 1ns/1ps
module tb_pipeline;
  logic clk = 0, reset = 1;
  wire [7:0] debug_pc, debug_dmem0;
  wire [63:0] debug_registers;
  wire [3:0] debug_flags;
  wire halted, debug_alu_select;
  wire debug_retire_valid;
  wire [7:0] debug_retire_pc;
  logic [7:0] expected_pc [0:255];
  logic [7:0] expected_regs [0:7];
  integer retired = 0;

  dual_alu_cpu dut (
    .clk(clk), .reset(reset), .debug_pc(debug_pc),
    .halted(halted), .debug_registers(debug_registers),
    .debug_flags(debug_flags), .debug_dmem0(debug_dmem0),
    .debug_alu_select(debug_alu_select),
    .debug_retire_valid(debug_retire_valid),
    .debug_retire_pc(debug_retire_pc)
  );
  always #5 clk = ~clk;
  initial begin
    $readmemh("expected_pc.hex", expected_pc);
    $readmemh("expected_registers.hex", expected_regs);
    repeat (3) @(negedge clk);
    reset = 0;
    for (int cycle = 0; cycle < 180; cycle++) begin
      @(posedge clk);
      #1;
      if (debug_retire_valid) begin
        if (retired >= 22 || debug_retire_pc !== expected_pc[retired])
          $fatal(1, "Retirement %0d: PC=%02h expected=%02h",
                 retired, debug_retire_pc, expected_pc[retired]);
        retired++;
      end
      if (halted) begin
        if (retired != 22 || debug_pc !== 8'h19)
          $fatal(1, "HALT: retired=%0d PC=%02h", retired, debug_pc);
        for (int i = 0; i < 8; i++)
          if (debug_registers[i*8 +: 8] !== expected_regs[i])
            $fatal(1, "r%0d: got=%02h expected=%02h",
                   i, debug_registers[i*8 +: 8], expected_regs[i]);
        if (debug_dmem0 !== 8'h08 || debug_flags !== 4'b0001)
          $fatal(1, "DMEM[0]=%02h flags=%b", debug_dmem0, debug_flags);
        repeat (3) @(posedge clk);
        #1;
        if (!halted || debug_pc !== 8'h19)
          $fatal(1, "HALT must hold state");
        $display("PASS: 22 retired instructions, 19-instruction ISA, pipeline hazards");
        $finish;
      end
    end
    $fatal(1, "TIMEOUT");
  end
endmodule
