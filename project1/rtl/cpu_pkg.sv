// cpu_pkg.sv - Ortak sabitler (Vivado'da once derlenmelidir)
package cpu_pkg;
  // ALU-1 islem kodlari
  localparam logic [1:0] A1_ADD = 2'b00;
  localparam logic [1:0] A1_SUB = 2'b01;
  localparam logic [1:0] A1_SLT = 2'b10;
  // ALU-2 islem kodlari
  localparam logic [2:0] A2_AND = 3'd0;
  localparam logic [2:0] A2_OR  = 3'd1;
  localparam logic [2:0] A2_XOR = 3'd2;
  localparam logic [2:0] A2_NOT = 3'd3;
  localparam logic [2:0] A2_SLL = 3'd4;
  localparam logic [2:0] A2_SRL = 3'd5;
  localparam logic [2:0] A2_SRA = 3'd6;
  // Dal kosullari
  localparam logic [1:0] BR_EQ = 2'b00;
  localparam logic [1:0] BR_NE = 2'b01;
  localparam logic [1:0] BR_LT = 2'b10;
  localparam logic [1:0] BR_GE = 2'b11;
endpackage
