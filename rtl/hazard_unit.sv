`timescale 1ns/1ps
module hazard_unit (
  input  logic       ex_load,
  input  logic [2:0] ex_rd,
  input  logic       id_valid,
  input  logic       id_uses_source1, id_uses_source2,
  input  logic [2:0] id_source1, id_source2,
  output logic       load_stall
);
  assign load_stall = ex_load && id_valid && (ex_rd != 3'd0) &&
                      ((id_uses_source1 && id_source1 == ex_rd) ||
                       (id_uses_source2 && id_source2 == ex_rd));
endmodule
