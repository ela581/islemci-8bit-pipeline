`timescale 1ns/1ps
module dual_alu_cpu (
  input  logic        clk,
  input  logic        reset,
  output logic [7:0]  debug_pc,
  output logic        halted,
  output logic [63:0] debug_registers,
  output logic [3:0]  debug_flags,
  output logic [7:0]  debug_dmem0,
  output logic        debug_alu_select,
  output logic        debug_retire_valid,
  output logic [7:0]  debug_retire_pc
);
  logic [7:0]  pc, next_pc;
  logic [15:0] fetched_instruction;
  logic        load_stall, redirect, ex_halt, halt_pending, stop_fetch;
  logic [7:0]  redirect_target;

  assign stop_fetch = halt_pending || ex_halt;
  assign next_pc    = redirect ? redirect_target : pc + 8'd1;

  pc_register program_counter (
    .clk(clk), .reset(reset),
    .enable(!stop_fetch && (redirect || !load_stall)),
    .next_pc(next_pc), .pc(pc));

  imem instruction_memory (.address(pc), .instruction(fetched_instruction));

  always_ff @(posedge clk)
    if (reset)        halt_pending <= 1'b0;
    else if (ex_halt) halt_pending <= 1'b1;

  logic        id_valid;
  logic [7:0]  id_pc;
  logic [15:0] id_instruction;

  pipeline_register #(.WIDTH(16)) if_id (
    .clk(clk), .reset(reset),
    .enable(!load_stall), .flush(redirect || stop_fetch),
    .valid_in(1'b1), .pc_in(pc), .data_in(fetched_instruction),
    .valid_out(id_valid), .pc_out(id_pc), .data_out(id_instruction));

  logic       id_reg_write, id_mem_read, id_mem_write, id_alu_select;
  logic [2:0] id_alu_op;
  logic       id_use_immediate, id_update_zn, id_update_cv;
  logic       id_branch, id_jump, id_halt;
  logic [1:0] id_branch_type;
  logic       id_uses_source1, id_uses_source2, id_source2_is_rd;

  control decoder (
    .instruction(id_instruction),
    .reg_write(id_reg_write), .mem_read(id_mem_read), .mem_write(id_mem_write),
    .alu_select(id_alu_select), .alu_op(id_alu_op),
    .use_immediate(id_use_immediate),
    .update_zn(id_update_zn), .update_cv(id_update_cv),
    .branch(id_branch), .branch_type(id_branch_type),
    .jump(id_jump), .halt(id_halt),
    .uses_source1(id_uses_source1), .uses_source2(id_uses_source2),
    .source2_is_rd(id_source2_is_rd));

  wire [2:0] id_rd      = id_instruction[11:9];
  wire [2:0] id_source1 = id_instruction[8:6];
  wire [2:0] id_source2 = id_source2_is_rd ? id_instruction[11:9] : id_instruction[5:3];
  wire [7:0] id_immediate = id_jump ? id_instruction[7:0]
                          : {{2{id_instruction[5]}}, id_instruction[5:0]};

  logic [7:0] id_data1, id_data2;
  logic       wb_write_enable;
  logic [2:0] wb_rd;
  logic [7:0] wb_data;

  regfile registers (
    .clk(clk), .reset(reset),
    .write_enable(wb_write_enable), .write_address(wb_rd), .write_data(wb_data),
    .read_address1(id_source1), .read_address2(id_source2),
    .read_data1(id_data1), .read_data2(id_data2),
    .all_registers(debug_registers));

  logic       ex_valid, ex_reg_write, ex_mem_read, ex_mem_write, ex_alu_select;
  logic [2:0] ex_alu_op;
  logic       ex_use_immediate, ex_update_zn, ex_update_cv;
  logic       ex_branch, ex_jump, ex_is_halt;
  logic [1:0] ex_branch_type;
  logic [2:0] ex_rd, ex_source1, ex_source2;
  logic [7:0] ex_pc, ex_data1, ex_data2, ex_immediate;

  pipeline_register #(.WIDTH(48)) id_ex (
    .clk(clk), .reset(reset),
    .enable(1'b1), .flush(redirect || ex_halt || load_stall),
    .valid_in(id_valid), .pc_in(id_pc),
    .data_in({id_reg_write, id_mem_read, id_mem_write, id_alu_select, id_alu_op,
              id_use_immediate, id_update_zn, id_update_cv,
              id_branch, id_branch_type, id_jump, id_halt,
              id_rd, id_source1, id_source2,
              id_data1, id_data2, id_immediate}),
    .valid_out(ex_valid), .pc_out(ex_pc),
    .data_out({ex_reg_write, ex_mem_read, ex_mem_write, ex_alu_select, ex_alu_op,
               ex_use_immediate, ex_update_zn, ex_update_cv,
               ex_branch, ex_branch_type, ex_jump, ex_is_halt,
               ex_rd, ex_source1, ex_source2,
               ex_data1, ex_data2, ex_immediate}));

  hazard_unit hazards (
    .ex_load(ex_valid && ex_mem_read), .ex_rd(ex_rd), .id_valid(id_valid),
    .id_uses_source1(id_uses_source1), .id_uses_source2(id_uses_source2),
    .id_source1(id_source1), .id_source2(id_source2),
    .load_stall(load_stall));

  logic       mem_valid, mem_reg_write;
  logic [2:0] mem_rd;
  logic [7:0] mem_result;
  logic [1:0] select1, select2;
  logic [7:0] operand1, operand2;

  forwarding_unit forwarding (
    .ex_source1(ex_source1), .ex_source2(ex_source2),
    .mem_reg_write(mem_valid && mem_reg_write), .mem_rd(mem_rd),
    .wb_reg_write(wb_write_enable), .wb_rd(wb_rd),
    .select1(select1), .select2(select2));

  assign operand1 = (select1 == 2'd1) ? mem_result :
                    (select1 == 2'd2) ? wb_data : ex_data1;
  assign operand2 = (select2 == 2'd1) ? mem_result :
                    (select2 == 2'd2) ? wb_data : ex_data2;

  wire [7:0] alu_b = ex_use_immediate ? ex_immediate : operand2;

  logic [7:0] alu1_result, alu2_result, ex_result;
  logic       alu1_carry, alu1_overflow, equal, less_than;

  alu1 alu_1 (
    .a(operand1), .b(alu_b), .op(ex_alu_op),
    .result(alu1_result), .carry(alu1_carry), .overflow(alu1_overflow),
    .equal(equal), .less_than(less_than));

  alu2 alu_2 (.a(operand1), .b(alu_b), .op(ex_alu_op), .result(alu2_result));

  assign ex_result = ex_alu_select ? alu2_result : alu1_result;

  logic branch_taken;
  always_comb begin
    case (ex_branch_type)
      2'd0:    branch_taken = equal;
      2'd1:    branch_taken = !equal;
      2'd2:    branch_taken = less_than;
      default: branch_taken = !less_than;
    endcase
  end

  assign redirect        = ex_valid && (ex_jump || (ex_branch && branch_taken));
  assign redirect_target = ex_pc + ex_immediate;
  assign ex_halt         = ex_valid && ex_is_halt;
  assign debug_alu_select = ex_valid && ex_alu_select;

  logic       mem_mem_read, mem_mem_write, mem_update_zn, mem_update_cv;
  logic       mem_carry, mem_overflow, mem_is_halt;
  logic [7:0] mem_pc, mem_store_data;

  pipeline_register #(.WIDTH(27)) ex_mem (
    .clk(clk), .reset(reset), .enable(1'b1), .flush(1'b0),
    .valid_in(ex_valid), .pc_in(ex_pc),
    .data_in({ex_reg_write, ex_mem_read, ex_mem_write, ex_update_zn, ex_update_cv,
              alu1_carry, alu1_overflow, ex_is_halt,
              ex_rd, ex_result, operand2}),
    .valid_out(mem_valid), .pc_out(mem_pc),
    .data_out({mem_reg_write, mem_mem_read, mem_mem_write, mem_update_zn, mem_update_cv,
               mem_carry, mem_overflow, mem_is_halt,
               mem_rd, mem_result, mem_store_data}));

  logic [7:0] mem_read_data;

  dmem data_memory (
    .clk(clk), .reset(reset), .write_enable(mem_valid && mem_mem_write),
    .address(mem_result), .write_data(mem_store_data),
    .read_data(mem_read_data), .word0(debug_dmem0));

  logic       wb_valid, wb_reg_write, wb_update_zn, wb_update_cv;
  logic       wb_carry, wb_overflow, wb_is_halt;
  logic [7:0] wb_pc;

  pipeline_register #(.WIDTH(17)) mem_wb (
    .clk(clk), .reset(reset), .enable(1'b1), .flush(1'b0),
    .valid_in(mem_valid), .pc_in(mem_pc),
    .data_in({mem_reg_write, mem_update_zn, mem_update_cv,
              mem_carry, mem_overflow, mem_is_halt,
              mem_rd, mem_mem_read ? mem_read_data : mem_result}),
    .valid_out(wb_valid), .pc_out(wb_pc),
    .data_out({wb_reg_write, wb_update_zn, wb_update_cv,
               wb_carry, wb_overflow, wb_is_halt,
               wb_rd, wb_data}));

  assign wb_write_enable = wb_valid && wb_reg_write;

  flags status_flags (
    .clk(clk), .reset(reset),
    .write_zn(wb_valid && wb_update_zn), .write_cv(wb_valid && wb_update_cv),
    .v_in(wb_overflow), .c_in(wb_carry), .n_in(wb_data[7]), .z_in(wb_data == 8'h00),
    .status(debug_flags));

  always_ff @(posedge clk) begin
    if (reset) begin
      debug_retire_valid <= 1'b0;
      debug_retire_pc    <= 8'h00;
      halted             <= 1'b0;
    end else begin
      debug_retire_valid <= wb_valid;
      if (wb_valid) debug_retire_pc <= wb_pc;
      if (wb_valid && wb_is_halt) halted <= 1'b1;
    end
  end
  assign debug_pc = debug_retire_pc;
endmodule
