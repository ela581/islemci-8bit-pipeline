// status_reg.sv - Durum bayraklari (Z, N, C, V)
module status_reg (
  input  logic       clk,
  input  logic       reset,
  input  logic       flag_write,   // Z/N guncelle
  input  logic       cv_write,     // C/V guncelle
  input  logic [7:0] result,       // yazmaca giden ALU sonucu
  input  logic       c_in,
  input  logic       v_in,
  output logic       z,
  output logic       n,
  output logic       c,
  output logic       v
);
  always_ff @(posedge clk) begin
    if (reset) begin
      z <= 1'b0; n <= 1'b0; c <= 1'b0; v <= 1'b0;
    end else begin
      if (flag_write) begin z <= (result == 8'h00); n <= result[7]; end
      if (flag_write && cv_write) begin c <= c_in; v <= v_in; end
    end
  end
endmodule
