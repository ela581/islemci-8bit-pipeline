// alu2.sv - ALU-2: AND, OR, XOR, NOT, SLL, SRL, SRA (kombinasyonel)
module alu2 import cpu_pkg::*; (
  input  logic [7:0] a,
  input  logic [7:0] b,       // kaydirma miktari b[2:0]; NOT icin yok sayilir
  input  logic [2:0] op,
  output logic [7:0] result
);
  logic [2:0] sh;
  assign sh = b[2:0];
  always_comb begin
    case (op)
      A2_AND:  result = a & b;
      A2_OR:   result = a | b;
      A2_XOR:  result = a ^ b;
      A2_NOT:  result = ~a;
      A2_SLL:  result = a << sh;
      A2_SRL:  result = a >> sh;
      A2_SRA:  result = $unsigned($signed(a) >>> sh);
      default: result = 8'h00;
    endcase
  end
endmodule
