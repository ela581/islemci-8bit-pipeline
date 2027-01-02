// pc.sv - Program sayaci (8 bit komut indeksi)
module pc (
  input  logic       clk,
  input  logic       reset,
  input  logic       halt,      // 1: PC sabit kalir
  input  logic       take,      // 1: PC = PC + offset (alinan dal veya jump)
  input  logic [7:0] offset,    // isaretli goreli ofset (mevcut PC'ye gore)
  output logic [7:0] pc_out
);
  logic [7:0] pc_next;
  always_comb begin
    if (halt)      pc_next = pc_out;
    else if (take) pc_next = pc_out + offset;   // 8 bit'e sarar
    else           pc_next = pc_out + 8'd1;
  end
  always_ff @(posedge clk) begin
    if (reset) pc_out <= 8'h00;
    else       pc_out <= pc_next;
  end
endmodule
