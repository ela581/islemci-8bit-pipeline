`timescale 1ns/1ps
module regfile (
  input  logic        clk, reset, write_enable,
  input  logic [2:0]  write_address,
  input  logic [7:0]  write_data,
  input  logic [2:0]  read_address1, read_address2,
  output logic [7:0]  read_data1, read_data2,
  output logic [63:0] all_registers
);
  logic [7:0] regs [1:7];

  always_ff @(posedge clk) begin
    if (reset)
      for (int k = 1; k < 8; k++) regs[k] <= 8'h00;
    else if (write_enable && write_address != 3'd0)
      regs[write_address] <= write_data;
  end

  always_comb begin
    if (read_address1 == 3'd0)                               read_data1 = 8'h00;
    else if (write_enable && write_address == read_address1) read_data1 = write_data;
    else                                                     read_data1 = regs[read_address1];

    if (read_address2 == 3'd0)                               read_data2 = 8'h00;
    else if (write_enable && write_address == read_address2) read_data2 = write_data;
    else                                                     read_data2 = regs[read_address2];
  end

  assign all_registers = {regs[7], regs[6], regs[5], regs[4],
                          regs[3], regs[2], regs[1], 8'h00};
endmodule
