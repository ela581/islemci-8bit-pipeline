`timescale 1ns/1ps
module pc_register (
  input  logic       clk, reset, enable,
  input  logic [7:0] next_pc,
  output logic [7:0] pc
);
  always_ff @(posedge clk)
    if (reset)       pc <= 8'h00;
    else if (enable) pc <= next_pc;
endmodule
