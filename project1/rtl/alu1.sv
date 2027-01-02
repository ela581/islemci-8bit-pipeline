// alu1.sv - ALU-1: ADD, SUB, SLT, etkin adres uretimi ve dal karsilastirmasi (kombinasyonel)
module alu1 import cpu_pkg::*; (
  input  logic [7:0] a,
  input  logic [7:0] b,
  input  logic [1:0] op,
  output logic [7:0] result,
  output logic       c,       // 8 bit toplama carry-out (SUB icin 1 = borc yok)
  output logic       v,       // isaretli tasma
  output logic       eq,      // a == b
  output logic       lt       // signed(a) < signed(b)
);
  logic [7:0] bx;
  logic       cin;
  logic [8:0] sum;
  logic [7:0] sres;
  logic       sub_mode;

  assign sub_mode = (op != A1_ADD);          // SUB ve SLT/dal karsilastirmasi cikarma kullanir
  assign bx  = sub_mode ? ~b : b;
  assign cin = sub_mode;
  assign sum = {1'b0, a} + {1'b0, bx} + {8'b0, cin};
  assign sres = sum[7:0];
  assign c   = sum[8];
  assign v   = (a[7] == bx[7]) && (sres[7] != a[7]);
  // a - b icin signed(a) < signed(b)  <=>  N xor V
  assign lt  = sres[7] ^ v;
  // not: dal/SLT icin op=SUB/SLT secilir; eq karsilastirma dogrudan operandlardan alinir
  assign eq  = (a == b);

  always_comb begin
    case (op)
      A1_ADD:  result = sres;
      A1_SUB:  result = sres;
      A1_SLT:  result = {7'b0, lt};
      default: result = sres;
    endcase
  end
endmodule
