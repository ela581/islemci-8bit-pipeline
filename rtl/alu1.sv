`timescale 1ns/1ps
module alu1 (
  input  logic [7:0] a, b,
  input  logic [2:0] op,
  output logic [7:0] result,
  output logic       carry, overflow,
  output logic       equal, less_than
);
  logic [8:0] sum, difference;
  assign sum        = {1'b0, a} + {1'b0, b};
  assign difference = {1'b0, a} + {1'b0, ~b} + 9'd1;
  assign equal      = (a == b);
  assign less_than  = ($signed(a) < $signed(b));

  always_comb begin
    result = sum[7:0]; carry = 1'b0; overflow = 1'b0;
    case (op)
      3'd0: begin
        carry    = sum[8];
        overflow = (a[7] == b[7]) && (sum[7] != a[7]);
      end
      3'd1: begin
        result   = difference[7:0];
        carry    = difference[8];
        overflow = (a[7] != b[7]) && (difference[7] != a[7]);
      end
      3'd2: result = {7'd0, less_than};
      default: ;
    endcase
  end
endmodule
