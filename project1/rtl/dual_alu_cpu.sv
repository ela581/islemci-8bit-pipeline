// dual_alu_cpu.sv - Cift ALU'lu 8 bit tek cevrimli islemci (ust modul)
module dual_alu_cpu #(
  parameter string IMEM_FILE = "all_instructions.hex"
) (
  input  logic        clk,
  input  logic        reset,
  output logic [7:0]  debug_pc,
  output logic        halted,
  output logic [63:0] debug_registers,  // r0 [7:0] ... r7 [63:56]
  output logic [3:0]  debug_flags,      // {V,C,N,Z}
  output logic [7:0]  debug_dmem0,
  output logic        debug_alu_select, // 0: ALU-1, 1: ALU-2
  output logic        illegal_instr     // ek debug: tanimsiz komut (NOP gibi calisir)
);
  // Komut
  logic [15:0] instr;
  logic [2:0]  rd, ra, rb;
  assign rd = instr[11:9];
  assign ra = instr[8:6];
  assign rb = instr[5:3];

  // Kontrol sinyalleri
  logic reg_write, mem_write, mem_to_reg, alu_src, src2_rd, alu_select;
  logic branch, jump, flag_write, cv_write, halt;
  logic [1:0] alu1_ctrl, br_cond;
  logic [2:0] alu2_ctrl;

  // Veri yolu
  logic [7:0] pc_val, imm8, rdata1, rdata2, alu_b;
  logic [7:0] alu1_res, alu2_res, alu_result, mem_rdata, wb_data, pc_offset;
  logic       a1_c, a1_v, a1_eq, a1_lt, br_true, take;
  logic       fz, fn, fc, fv;

  assign imm8 = {{2{instr[5]}}, instr[5:0]};            // isaretli imm6 -> 8 bit

  imem #(.IMEM_FILE(IMEM_FILE)) u_imem (.addr(pc_val), .instr(instr));

  control u_ctrl (
    .instr(instr), .reg_write(reg_write), .mem_write(mem_write), .mem_to_reg(mem_to_reg),
    .alu_src(alu_src), .src2_rd(src2_rd), .alu1_ctrl(alu1_ctrl), .alu2_ctrl(alu2_ctrl),
    .alu_select(alu_select), .branch(branch), .br_cond(br_cond), .jump(jump),
    .flag_write(flag_write), .cv_write(cv_write), .halt(halt), .illegal(illegal_instr)
  );

  regfile u_rf (
    .clk(clk), .reset(reset), .we(reg_write), .waddr(rd), .wdata(wb_data),
    .raddr1(ra), .raddr2(src2_rd ? rd : rb), .rdata1(rdata1), .rdata2(rdata2),
    .all_regs(debug_registers)
  );

  assign alu_b = alu_src ? imm8 : rdata2;

  alu1 u_alu1 (.a(rdata1), .b(alu_b), .op(alu1_ctrl), .result(alu1_res),
               .c(a1_c), .v(a1_v), .eq(a1_eq), .lt(a1_lt));
  alu2 u_alu2 (.a(rdata1), .b(rdata2), .op(alu2_ctrl), .result(alu2_res));

  result_mux u_mux (.alu1_result(alu1_res), .alu2_result(alu2_res), .alu_select(alu_select),
                    .mem_data(mem_rdata), .mem_to_reg(mem_to_reg),
                    .alu_result(alu_result), .wb_data(wb_data));

  dmem u_dmem (.clk(clk), .reset(reset), .we(mem_write), .addr(alu1_res), .wdata(rdata2),
               .rdata(mem_rdata), .dmem0(debug_dmem0));

  status_reg u_status (.clk(clk), .reset(reset), .flag_write(flag_write), .cv_write(cv_write),
                       .result(alu_result), .c_in(a1_c), .v_in(a1_v),
                       .z(fz), .n(fn), .c(fc), .v(fv));

  // Dal karari: dogrudan yazmac karsilastirmasi (bayrak kullanilmaz)
  always_comb begin
    case (br_cond)
      2'b00:   br_true = a1_eq;
      2'b01:   br_true = ~a1_eq;
      2'b10:   br_true = a1_lt;
      default: br_true = ~a1_lt;
    endcase
  end
  assign take      = jump | (branch & br_true);
  assign pc_offset = jump ? instr[7:0] : imm8;

  pc u_pc (.clk(clk), .reset(reset), .halt(halt), .take(take), .offset(pc_offset), .pc_out(pc_val));

  assign debug_pc         = pc_val;
  assign halted           = halt;
  assign debug_flags      = {fv, fc, fn, fz};
  assign debug_alu_select = alu_select;
endmodule
