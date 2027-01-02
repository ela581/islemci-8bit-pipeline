`timescale 1ns/1ps
module dmem (
  input  logic       clk, reset, write_enable,
  input  logic [7:0] address, write_data,
  output logic [7:0] read_data,
  output logic [7:0] word0
);
  logic [7:0] words [0:255];
  always_ff @(posedge clk) begin
    if (reset)
      for (int k = 0; k < 256; k++) words[k] <= 8'h00;
    else if (write_enable)
      words[address] <= write_data;
  end
  assign read_data = words[address];
  assign word0     = words[0];
endmodule
