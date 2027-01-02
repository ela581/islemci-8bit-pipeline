`timescale 1ns/1ps
module flags (
  input  logic       clk, reset,
  input  logic       write_zn, write_cv,
  input  logic       v_in, c_in, n_in, z_in,
  output logic [3:0] status
);
  always_ff @(posedge clk) begin
    if (reset) status <= 4'b0000;
    else begin
      if (write_cv) status[3:2] <= {v_in, c_in};
      if (write_zn) status[1:0] <= {n_in, z_in};
    end
  end
endmodule
