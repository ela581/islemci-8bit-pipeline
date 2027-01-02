`timescale 1ns/1ps
module tb_hazards;
  logic clk = 0, reset = 1;
  wire [7:0] debug_pc, debug_dmem0;
  wire [63:0] debug_registers;
  wire [3:0] debug_flags;
  wire halted, debug_alu_select;
  wire debug_retire_valid;
  wire [7:0] debug_retire_pc;
  integer count = 0, stalls = 0;
  logic [7:0] expected_pc [0:23];

  dual_alu_cpu dut (
    .clk(clk), .reset(reset), .debug_pc(debug_pc),
    .halted(halted), .debug_registers(debug_registers),
    .debug_flags(debug_flags), .debug_dmem0(debug_dmem0),
    .debug_alu_select(debug_alu_select),
    .debug_retire_valid(debug_retire_valid),
    .debug_retire_pc(debug_retire_pc)
  );
  always #5 clk = ~clk;
  function automatic [15:0] r(input [3:0] op,
                                input [2:0] rd, ra, rb, fn);
    r = {op, rd, ra, rb, fn};
  endfunction
  function automatic [15:0] i(input [3:0] op,
                                input [2:0] rd, ra, input [5:0] imm);
    i = {op, rd, ra, imm};
  endfunction
  initial begin
    #1; // Let the IMEM's initial $readmemh finish before replacing its program.
    for (int k = 0; k < 256; k++) dut.instruction_memory.words[k] = 16'h3000;
    dut.instruction_memory.words[0]  = i(4'h4, 1, 0, 31);
    dut.instruction_memory.words[1]  = i(4'h4, 1, 1, 31);
    dut.instruction_memory.words[2]  = i(4'h4, 1, 1, 31);
    dut.instruction_memory.words[3]  = i(4'h4, 1, 1, 31);
    dut.instruction_memory.words[4]  = i(4'h4, 1, 1, 4); // Signed overflow: 7c + 4
    dut.instruction_memory.words[5]  = i(4'h4, 2, 0, 1);
    dut.instruction_memory.words[6]  = r(4'h0, 3, 1, 2, 2); // 80 - 01 = 7f
    dut.instruction_memory.words[7]  = r(4'h1, 4, 1, 2, 2); // SRA preserves C/V
    dut.instruction_memory.words[8]  = r(4'h1, 5, 1, 2, 3); // SLT preserves C/V
    dut.instruction_memory.words[9]  = i(4'hf, 5, 0, 0);
    dut.instruction_memory.words[10] = i(4'hb, 6, 0, 0);
    dut.instruction_memory.words[11] = r(4'h0, 7, 6, 5, 0); // Load-use stall
    dut.instruction_memory.words[12] = i(4'h8, 7, 7, 2);
    dut.instruction_memory.words[13] = i(4'h4, 7, 0, 0); // Flushed
    dut.instruction_memory.words[14] = i(4'h9, 7, 5, 2);
    dut.instruction_memory.words[15] = i(4'h4, 7, 0, 0); // Flushed
    dut.instruction_memory.words[16] = i(4'ha, 2, 1, 2);
    dut.instruction_memory.words[17] = i(4'h4, 7, 0, 0); // Flushed
    dut.instruction_memory.words[18] = i(4'hc, 2, 1, 2); // Not taken
    dut.instruction_memory.words[19] = 16'h2002;
    dut.instruction_memory.words[20] = i(4'h4, 7, 0, 0); // Flushed
    dut.instruction_memory.words[21] = i(4'h4, 0, 0, 0); // r0 unchanged; flags set
    dut.instruction_memory.words[22] = i(4'h4, 3, 0, 2);
    dut.instruction_memory.words[23] = i(4'h4, 3, 3, 6'h3f);
    dut.instruction_memory.words[24] = i(4'h9, 3, 0, 6'h3f); // Loop back -1
    dut.instruction_memory.words[25] = 16'h3000;
    for (int k = 0; k <= 12; k++) expected_pc[k] = k;
    expected_pc[13] = 14; expected_pc[14] = 16;
    expected_pc[15] = 18; expected_pc[16] = 19;
    expected_pc[17] = 21; expected_pc[18] = 22;
    expected_pc[19] = 23; expected_pc[20] = 24;
    expected_pc[21] = 23; expected_pc[22] = 24;
    expected_pc[23] = 25;
    repeat (3) @(negedge clk);
    reset = 0;
    for (int cycle = 0; cycle < 180; cycle++) begin
      @(posedge clk);
      if (dut.load_stall) stalls++;
      #1;
      if (debug_retire_valid) begin
        if (count >= 24 || debug_retire_pc !== expected_pc[count])
          $fatal(1, "Retirement %0d: PC=%02h", count, debug_retire_pc);
        count++;
      end
      if (debug_retire_valid && debug_retire_pc == 8'h07 &&
          debug_flags !== 4'b1110)
        $fatal(1, "SRA must preserve C/V; flags=%b", debug_flags);
      if (halted) begin
        if (count != 24 || stalls != 1 || debug_pc !== 25 ||
            debug_registers !== 64'h020101c000018000 ||
            debug_dmem0 !== 8'h01 || debug_flags !== 4'b0101)
          $fatal(1, "Final: count=%0d stalls=%0d pc=%02h regs=%016h mem=%02h flags=%b",
                 count, stalls, debug_pc, debug_registers, debug_dmem0, debug_flags);
        $display("PASS: forwarding, load-use, branch flush, negative offset, flags, r0");
        $finish;
      end
    end
    $fatal(1, "TIMEOUT");
  end
endmodule
