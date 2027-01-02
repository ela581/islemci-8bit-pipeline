`timescale 1ns/1ps
module imem (
  input  logic [7:0]  address,
  output logic [15:0] instruction
);
  logic [15:0] words [0:255];
  initial begin
    for (int k = 0; k < 256; k++) words[k] = 16'h3000;
    $readmemh("all_instructions.hex", words);
  end
  assign instruction = words[address];
endmodule
