`timescale 1ns/1ps
module alu2 (
  input  logic [7:0] a, b,
  input  logic [2:0] op,
  output logic [7:0] result
);
  logic signed [7:0] signed_a, arithmetic_shift;
  assign signed_a         = a;
  assign arithmetic_shift = signed_a >>> b[2:0];

  always_comb begin
    case (op)
      3'd0: result = a & b;
      3'd1: result = a | b;
      3'd2: result = a ^ b;
      3'd3: result = ~a;
      3'd4: result = a << b[2:0];
      3'd5: result = a >> b[2:0];
      3'd6: result = arithmetic_shift;
      default: result = 8'h00;
    endcase
  end
endmodule
