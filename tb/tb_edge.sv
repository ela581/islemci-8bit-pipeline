`timescale 1ns/1ps
module tb_edge;
  logic clk = 0, reset = 1;
  wire [7:0] debug_pc, debug_dmem0, debug_retire_pc;
  wire [63:0] debug_registers;
  wire [3:0] debug_flags;
  wire halted, debug_alu_select, debug_retire_valid;

  logic [7:0] exp_pc    [0:39];
  logic [2:0] exp_rd    [0:39];
  logic [7:0] exp_value [0:39];
  logic [3:0] exp_flags [0:39];
  integer total = 0, count = 0, stalls = 0, flushes = 0, cycles = 0;

  dual_alu_cpu dut (
    .clk(clk), .reset(reset), .debug_pc(debug_pc),
    .halted(halted), .debug_registers(debug_registers),
    .debug_flags(debug_flags), .debug_dmem0(debug_dmem0),
    .debug_alu_select(debug_alu_select),
    .debug_retire_valid(debug_retire_valid),
    .debug_retire_pc(debug_retire_pc));

  always #5 clk = ~clk;

  function automatic [15:0] r(input [3:0] op, input [2:0] rd, ra, rb, fn);
    r = {op, rd, ra, rb, fn};
  endfunction
  function automatic [15:0] i(input [3:0] op, input [2:0] rd, ra, input [5:0] imm);
    i = {op, rd, ra, imm};
  endfunction

  task automatic run(input [7:0] pc, input [15:0] code, input [2:0] rd,
                     input [7:0] value, input [3:0] flags);
    dut.instruction_memory.words[pc] = code;
    exp_pc[total] = pc; exp_rd[total] = rd;
    exp_value[total] = value; exp_flags[total] = flags;
    total++;
  endtask

  initial begin
    #1;
    for (int k = 0; k < 256; k++) dut.instruction_memory.words[k] = 16'h3000;
    run( 0, i(4'h4,1,0,6'h3f),   1, 8'hff, 4'b0010);
    run( 1, i(4'h4,2,0,1),       2, 8'h01, 4'b0000);
    run( 2, r(4'h0,3,1,2,0),     3, 8'h00, 4'b0101);
    run( 3, r(4'h0,3,2,1,2),     3, 8'h02, 4'b0000);
    run( 4, r(4'h0,3,1,2,2),     3, 8'hfe, 4'b0110);
    run( 5, i(4'h4,4,0,7),       4, 8'h07, 4'b0000);
    run( 6, r(4'h1,5,1,0,0),     5, 8'hff, 4'b0010);
    run( 7, r(4'h1,5,1,0,1),     5, 8'hff, 4'b0010);
    run( 8, r(4'h1,5,1,0,2),     5, 8'hff, 4'b0010);
    run( 9, r(4'h1,5,2,4,0),     5, 8'h80, 4'b0010);
    run(10, r(4'h1,5,5,4,1),     5, 8'h01, 4'b0000);
    run(11, r(4'h1,6,2,4,0),     6, 8'h80, 4'b0010);
    run(12, r(4'h1,6,6,4,2),     6, 8'hff, 4'b0010);
    run(13, r(4'h1,6,2,4,0),     6, 8'h80, 4'b0010);
    run(14, i(4'h4,7,6,6'h3f),   7, 8'h7f, 4'b1100);
    run(15, r(4'h0,5,1,2,4),     5, 8'h01, 4'b1100);
    run(16, r(4'h0,5,0,0,5),     5, 8'h00, 4'b1101);
    run(17, r(4'h0,5,1,2,6),     5, 8'hfe, 4'b1110);
    run(18, r(4'h0,5,1,0,7),     5, 8'h00, 4'b1101);
    run(19, r(4'h1,5,6,7,3),     5, 8'h01, 4'b1100);
    run(20, r(4'h1,5,7,6,3),     5, 8'h00, 4'b1101);
    run(21, i(4'hf,7,0,6'h3f),   0, 8'h00, 4'b1101);
    run(22, i(4'hb,3,0,6'h3f),   3, 8'h7f, 4'b1101);
    run(23, r(4'h0,3,3,2,0),     3, 8'h80, 4'b1010);
    run(24, r(4'h0,3,3,3,2),     3, 8'h00, 4'b0101);
    run(25, i(4'h4,0,2,6'h3f),   0, 8'h00, 4'b0101);
    run(26, i(4'ha,7,6,2),       0, 8'h00, 4'b0101);
    dut.instruction_memory.words[27] = i(4'h4,2,0,0);
    run(28, i(4'hc,6,7,2),       0, 8'h00, 4'b0101);
    dut.instruction_memory.words[29] = i(4'h4,2,0,0);
    run(30, i(4'ha,6,7,2),       0, 8'h00, 4'b0101);
    run(31, i(4'h8,2,1,5),       0, 8'h00, 4'b0101);
    run(32, i(4'hb,4,0,6'h3f),   4, 8'h7f, 4'b0101);
    run(33, i(4'hf,4,0,0),       0, 8'h00, 4'b0101);
    run(34, i(4'hb,5,0,0),       5, 8'h7f, 4'b0101);
    run(35, i(4'h9,4,5,2),       0, 8'h00, 4'b0101);
    run(36, i(4'h4,5,0,6'h20),   5, 8'he0, 4'b0010);
    run(37, 16'h2002,            0, 8'h00, 4'b0010);
    dut.instruction_memory.words[38] = i(4'h4,2,0,0);
    run(39, 16'h3000,            0, 8'h00, 4'b0010);

    repeat (3) @(negedge clk);
    reset = 0;
    while (!halted && cycles < 200) begin
      @(posedge clk);
      if (dut.load_stall) stalls++;
      if (dut.redirect) flushes++;
      #1;
      cycles++;
      if (debug_retire_valid) begin
        if (count >= total || debug_retire_pc !== exp_pc[count])
          $fatal(1, "Retirement %0d: PC=%02h", count, debug_retire_pc);
        if (debug_registers[exp_rd[count]*8 +: 8] !== exp_value[count] ||
            debug_flags !== exp_flags[count])
          $fatal(1, "PC=%02h r%0d=%02h (exp %02h) flags=%b (exp %b)",
                 debug_retire_pc, exp_rd[count],
                 debug_registers[exp_rd[count]*8 +: 8], exp_value[count],
                 debug_flags, exp_flags[count]);
        count++;
      end
    end
    if (!halted || count != total || stalls != 3 || flushes != 3 ||
        debug_registers !== 64'h7f80e07f0001ff00 || debug_dmem0 !== 8'h7f)
      $fatal(1, "Final: retired=%0d stalls=%0d flushes=%0d regs=%016h mem=%02h",
             count, stalls, flushes, debug_registers, debug_dmem0);
    $display("PASS: edge cases, retired=%0d stalls=%0d flushes=%0d cycles=%0d",
             count, stalls, flushes, cycles);
    $finish;
  end
endmodule
