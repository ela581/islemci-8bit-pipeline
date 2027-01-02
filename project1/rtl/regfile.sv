// regfile.sv - 8 x 8 bit yazmac dosyasi, r0 = 0 (sabit), 2 okuma + 1 yazma portu
module regfile (
  input  logic        clk,
  input  logic        reset,
  input  logic        we,
  input  logic [2:0]  waddr,
  input  logic [7:0]  wdata,
  input  logic [2:0]  raddr1,
  input  logic [2:0]  raddr2,
  output logic [7:0]  rdata1,
  output logic [7:0]  rdata2,
  output logic [63:0] all_regs   // debug: r0 [7:0] ... r7 [63:56]
);
  logic [7:0] regs [1:7];
  assign rdata1 = (raddr1 == 3'd0) ? 8'h00 : regs[raddr1];
  assign rdata2 = (raddr2 == 3'd0) ? 8'h00 : regs[raddr2];
  always_ff @(posedge clk) begin
    if (reset) begin
      for (int i = 1; i < 8; i++) regs[i] <= 8'h00;
    end else if (we && waddr != 3'd0) begin   // r0'a yazma engellenir
      regs[waddr] <= wdata;
    end
  end
  always_comb begin
    all_regs[7:0] = 8'h00;
    for (int i = 1; i < 8; i++) all_regs[i*8 +: 8] = regs[i];
  end
endmodule
