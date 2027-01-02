// imem.sv - 256 x 16 komut bellegi, kombinasyonel okuma
module imem #(parameter string IMEM_FILE = "all_instructions.hex") (
  input  logic [7:0]  addr,
  output logic [15:0] instr
);
  logic [15:0] mem [0:255];
  initial begin
    for (int i = 0; i < 256; i++) mem[i] = 16'h3000; // kullanilmayan alan = HALT
    $readmemh(IMEM_FILE, mem);
  end
  assign instr = mem[addr];
endmodule
