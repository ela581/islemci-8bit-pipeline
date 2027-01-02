// result_mux.sv - ALU sonuc secimi (ALUSelect) ve geri yazma secimi (MemToReg)
module result_mux (
  input  logic [7:0] alu1_result,
  input  logic [7:0] alu2_result,
  input  logic       alu_select,
  input  logic [7:0] mem_data,
  input  logic       mem_to_reg,
  output logic [7:0] alu_result,   // bayraklar bu degerden hesaplanir
  output logic [7:0] wb_data       // yazmac dosyasina giden deger
);
  assign alu_result = alu_select ? alu2_result : alu1_result;
  assign wb_data    = mem_to_reg ? mem_data    : alu_result;
endmodule
