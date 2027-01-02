`timescale 1ns/1ps
module pipeline_register #(parameter int WIDTH = 16) (
  input  logic             clk, reset, enable, flush,
  input  logic             valid_in,
  input  logic [7:0]       pc_in,
  input  logic [WIDTH-1:0] data_in,
  output logic             valid_out,
  output logic [7:0]       pc_out,
  output logic [WIDTH-1:0] data_out
);
  always_ff @(posedge clk) begin
    if (reset || flush) begin
      valid_out <= 1'b0;
      pc_out    <= 8'h00;
      data_out  <= '0;
    end else if (enable) begin
      valid_out <= valid_in;
      pc_out    <= pc_in;
      data_out  <= data_in;
    end
  end
endmodule
