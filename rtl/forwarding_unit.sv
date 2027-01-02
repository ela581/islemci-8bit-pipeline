`timescale 1ns/1ps
module forwarding_unit (
  input  logic [2:0] ex_source1, ex_source2,
  input  logic       mem_reg_write,
  input  logic [2:0] mem_rd,
  input  logic       wb_reg_write,
  input  logic [2:0] wb_rd,
  output logic [1:0] select1, select2
);
  always_comb begin
    select1 = 2'd0; select2 = 2'd0;
    if (mem_reg_write && mem_rd != 3'd0 && mem_rd == ex_source1)    select1 = 2'd1;
    else if (wb_reg_write && wb_rd != 3'd0 && wb_rd == ex_source1)  select1 = 2'd2;
    if (mem_reg_write && mem_rd != 3'd0 && mem_rd == ex_source2)    select2 = 2'd1;
    else if (wb_reg_write && wb_rd != 3'd0 && wb_rd == ex_source2)  select2 = 2'd2;
  end
endmodule
