// dmem.sv - 256 x 8 veri bellegi, kombinasyonel okuma, senkron yazma
module dmem #(parameter bit CLEAR_ON_RESET = 1'b1) (
  input  logic       clk,
  input  logic       reset,
  input  logic       we,
  input  logic [7:0] addr,
  input  logic [7:0] wdata,
  output logic [7:0] rdata,
  output logic [7:0] dmem0      // debug: DMEM[0]
);
  logic [7:0] mem [0:255];
  assign rdata = mem[addr];
  assign dmem0 = mem[0];
  // Her kelime kendi always_ff blogunda: reset'te temizlenir, aksi halde adres eslesirse yazilir
  for (genvar i = 0; i < 256; i++) begin : g_word
    always_ff @(posedge clk) begin
      if (reset && CLEAR_ON_RESET) mem[i] <= 8'h00;
      else if (we && addr == i[7:0]) mem[i] <= wdata;
    end
  end
endmodule
