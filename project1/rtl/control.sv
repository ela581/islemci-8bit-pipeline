// control.sv - Kombinasyonel kontrol birimi (komut cozucu)
module control import cpu_pkg::*; (
  input  logic [15:0] instr,
  output logic        reg_write,
  output logic        mem_write,
  output logic        mem_to_reg,
  output logic        alu_src,      // 1: ALU-1 B girisi = isaret genisletilmis imm6
  output logic        src2_rd,      // 1: 2. okuma portu Rd'yi okur (SW ve dallar)
  output logic [1:0]  alu1_ctrl,
  output logic [2:0]  alu2_ctrl,
  output logic        alu_select,   // 0: ALU-1 sonucu, 1: ALU-2 sonucu
  output logic        branch,
  output logic [1:0]  br_cond,
  output logic        jump,
  output logic        flag_write,   // Z/N guncelle
  output logic        cv_write,     // C/V guncelle (ADD/SUB/ADDI)
  output logic        halt,
  output logic        illegal
);
  logic [3:0] opcode;
  logic [2:0] func;
  assign opcode = instr[15:12];
  assign func   = instr[2:0];

  always_comb begin
    // Varsayilan: NOP (yan etki yok)
    reg_write = 1'b0; mem_write = 1'b0; mem_to_reg = 1'b0; alu_src = 1'b0;
    src2_rd = 1'b0; alu1_ctrl = A1_ADD; alu2_ctrl = A2_AND; alu_select = 1'b0;
    branch = 1'b0; br_cond = BR_EQ; jump = 1'b0; flag_write = 1'b0; cv_write = 1'b0;
    halt = 1'b0; illegal = 1'b0;

    case (opcode)
      4'h0: begin // R-tipi: ADD SUB AND OR XOR NOT
        reg_write = 1'b1; flag_write = 1'b1;
        case (func)
          3'b000: begin alu1_ctrl = A1_ADD; cv_write = 1'b1; end
          3'b010: begin alu1_ctrl = A1_SUB; cv_write = 1'b1; end
          3'b100: begin alu_select = 1'b1; alu2_ctrl = A2_AND; end
          3'b101: begin alu_select = 1'b1; alu2_ctrl = A2_OR;  end
          3'b110: begin alu_select = 1'b1; alu2_ctrl = A2_XOR; end
          3'b111: begin alu_select = 1'b1; alu2_ctrl = A2_NOT; end
          default: begin reg_write = 1'b0; flag_write = 1'b0; illegal = 1'b1; end
        endcase
      end
      4'h1: begin // R-tipi: SLL SRL SRA SLT
        reg_write = 1'b1; flag_write = 1'b1;
        case (func)
          3'b000: begin alu_select = 1'b1; alu2_ctrl = A2_SLL; end
          3'b001: begin alu_select = 1'b1; alu2_ctrl = A2_SRL; end
          3'b010: begin alu_select = 1'b1; alu2_ctrl = A2_SRA; end
          3'b011: begin alu1_ctrl = A1_SLT; end
          default: begin reg_write = 1'b0; flag_write = 1'b0; illegal = 1'b1; end
        endcase
      end
      4'h2: begin // J
        if (instr[11:8] == 4'h0) jump = 1'b1; else illegal = 1'b1;
      end
      4'h3: begin // HALT = 0x3000
        if (instr == 16'h3000) halt = 1'b1; else illegal = 1'b1;
      end
      4'h4: begin // ADDI
        reg_write = 1'b1; alu_src = 1'b1; alu1_ctrl = A1_ADD;
        flag_write = 1'b1; cv_write = 1'b1;
      end
      4'hB: begin // LW
        reg_write = 1'b1; mem_to_reg = 1'b1; alu_src = 1'b1; alu1_ctrl = A1_ADD;
      end
      4'hF: begin // SW
        mem_write = 1'b1; alu_src = 1'b1; alu1_ctrl = A1_ADD; src2_rd = 1'b1;
      end
      4'h8, 4'h9, 4'hA, 4'hC: begin // BEQ BNE BLT BGE
        branch = 1'b1; src2_rd = 1'b1; alu1_ctrl = A1_SUB;
        case (opcode)
          4'h8: br_cond = BR_EQ;
          4'h9: br_cond = BR_NE;
          4'hA: br_cond = BR_LT;
          default: br_cond = BR_GE;
        endcase
      end
      default: illegal = 1'b1;
    endcase
  end
endmodule
