`timescale 1ns/1ps
module control (
  input  logic [15:0] instruction,
  output logic        reg_write, mem_read, mem_write,
  output logic        alu_select,
  output logic [2:0]  alu_op,
  output logic        use_immediate,
  output logic        update_zn, update_cv,
  output logic        branch,
  output logic [1:0]  branch_type,
  output logic        jump, halt,
  output logic        uses_source1, uses_source2,
  output logic        source2_is_rd
);
  wire [3:0] opcode = instruction[15:12];
  wire [2:0] func   = instruction[2:0];

  always_comb begin
    reg_write = 0; mem_read = 0; mem_write = 0;
    alu_select = 0; alu_op = 3'd0; use_immediate = 0;
    update_zn = 0; update_cv = 0;
    branch = 0; branch_type = 2'd0; jump = 0; halt = 0;
    uses_source1 = 0; uses_source2 = 0; source2_is_rd = 0;

    case (opcode)
      4'b0000: case (func)
        3'b000: begin reg_write = 1; alu_op = 3'd0; update_cv = 1; end
        3'b010: begin reg_write = 1; alu_op = 3'd1; update_cv = 1; end
        3'b100: begin reg_write = 1; alu_select = 1; alu_op = 3'd0; end
        3'b101: begin reg_write = 1; alu_select = 1; alu_op = 3'd1; end
        3'b110: begin reg_write = 1; alu_select = 1; alu_op = 3'd2; end
        3'b111: begin reg_write = 1; alu_select = 1; alu_op = 3'd3; end
        default: ;
      endcase
      4'b0001: case (func)
        3'b000: begin reg_write = 1; alu_select = 1; alu_op = 3'd4; end
        3'b001: begin reg_write = 1; alu_select = 1; alu_op = 3'd5; end
        3'b010: begin reg_write = 1; alu_select = 1; alu_op = 3'd6; end
        3'b011: begin reg_write = 1; alu_op = 3'd2; end
        default: ;
      endcase
      4'b0100: begin reg_write = 1; use_immediate = 1; update_cv = 1; uses_source1 = 1; end
      4'b1011: begin reg_write = 1; mem_read = 1; use_immediate = 1; uses_source1 = 1; end
      4'b1111: begin mem_write = 1; use_immediate = 1;
                     uses_source1 = 1; uses_source2 = 1; source2_is_rd = 1; end
      4'b1000, 4'b1001, 4'b1010, 4'b1100: begin
        branch = 1; alu_op = 3'd1;
        uses_source1 = 1; uses_source2 = 1; source2_is_rd = 1;
        branch_type = (opcode == 4'b1000) ? 2'd0 :
                      (opcode == 4'b1001) ? 2'd1 :
                      (opcode == 4'b1010) ? 2'd2 : 2'd3;
      end
      4'b0010: jump = (instruction[11:8] == 4'h0);
      4'b0011: halt = (instruction[11:0] == 12'h000);
      default: ;
    endcase

    if (opcode == 4'b0000 && reg_write) begin
      uses_source1 = 1;
      uses_source2 = (func != 3'b111);
      update_zn = 1;
    end
    if (opcode == 4'b0001 && reg_write) begin
      uses_source1 = 1; uses_source2 = 1; update_zn = 1;
    end
    if (opcode == 4'b0100) update_zn = 1;
  end
endmodule
