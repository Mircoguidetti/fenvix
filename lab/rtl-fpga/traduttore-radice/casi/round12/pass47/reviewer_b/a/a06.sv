// small rv32i core, multi-cycle, unified memory port, csr counters
package rv; typedef enum logic [6:0] {LUI = 7'h37, AUIPC = 7'h17, JAL = 7'h6f, JALR = 7'h67, BR = 7'h63, LD = 7'h03, ST = 7'h23, OPI = 7'h13, OPR = 7'h33, SYS = 7'h73} op_e;
  typedef enum {F, D, X, M, W} st_e;
  typedef union packed { logic [31:0] raw; struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; op_e op;} r; struct packed {logic [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; op_e op;} i; } ins_t;
  function automatic logic [31:0] immgen(ins_t x); case (x.r.op) LUI, AUIPC: return {x.raw[31:12], 12'h0}; JAL: return 32'(signed'({x.raw[31], x.raw[19:12], x.raw[20], x.raw[30:21], 1'b0})); BR: return 32'(signed'({x.raw[31], x.raw[7], x.raw[30:25], x.raw[11:8], 1'b0})); ST: return {{20{x.raw[31]}}, x.raw[31:25], x.raw[11:7]}; default: return 32'(signed'(x.i.imm)); endcase endfunction
  function automatic logic [31:0] alu(logic [2:0] f, logic alt, logic [31:0] a, b); unique case (f) 0: alu = alt ? a - b : a + b; 1: alu = a << b[4:0]; 2: alu = {31'b0, $signed(a) < $signed(b)}; 3: alu = 32'(a < b); 4: alu = a ^ b; 5: alu = alt ? $signed(a) >>> b[4:0] : a >> b[4:0]; 6: alu = a | b; 7: alu = a & b; endcase endfunction
endpackage
module a06 import rv::*; (input logic clk, rst, output logic [31:0] addr, wdata, output logic [3:0] wstrb, output logic req, input logic gnt, input logic [31:0] rdata, output logic trap, output logic [31:0] dbg_pc, input logic [4:0] dbg_r, output logic [31:0] dbg_x);
  st_e s; ins_t ir; logic [31:0] pc, a, b, r, x[32], im; logic [63:0] cyc, ret; logic take;
  assign im = immgen(ir); assign dbg_pc = pc, dbg_x = dbg_r == 0 ? 0 : x[dbg_r];
  always_comb case (ir.r.f3[2:1]) 2'b00: take = (a == b) ^ ir.r.f3[0]; 2'b10: take = ($signed(a) < $signed(b)) ^ ir.r.f3[0]; 2'b11: take = (a < b) ^ ir.r.f3[0]; default: take = 0; endcase
  always_comb begin req = s == F || s == M; addr = s == F ? pc : {r[31:2], 2'b0}; wdata = b << {r[1:0], 3'b0}; wstrb = '0; if (s == M && ir.r.op == ST) wstrb = 4'((ir.r.f3 == 0 ? 1 : ir.r.f3 == 1 ? 3 : 15) << r[1:0]); end
  logic [31:0] ldw; assign ldw = rdata >> 8 * r[1:0];
  always_ff @(posedge clk) begin cyc <= cyc + 1;
    if (rst) begin s <= F; pc <= 32'h80; trap <= 0; cyc <= 0; ret <= 0; end else case (s)
      F: if (gnt) begin ir <= rdata; s <= D; end
      D: begin a <= ir.r.rs1 ? x[ir.r.rs1] : 0; b <= ir.r.rs2 ? x[ir.r.rs2] : 0; s <= X; end
      X: begin s <= W; case (ir.r.op) LUI: r <= im; AUIPC: r <= pc + im; JAL, JALR: r <= pc + 4; OPI: r <= alu(ir.r.f3, ir.r.f3 == 5 && ir.raw[30], a, im); OPR: r <= alu(ir.r.f3, ir.raw[30], a, b); LD, ST: begin r <= a + im; s <= M; end
          SYS: case (ir.i.imm) 12'hc00: r <= cyc[31:0]; 12'hc80: r <= cyc[63:32]; 12'hc02: r <= ret[31:0]; default: r <= 0; endcase BR: ; default: begin trap <= 1; s <= X; end endcase end
      M: if (gnt) begin s <= W; if (ir.r.op == LD) case (ir.r.f3) 0: r <= 32'(signed'(ldw[7:0])); 1: r <= 32'(signed'(ldw[15:0])); 4: r <= 32'(ldw[7:0]); 5: r <= 32'(ldw[15:0]); default: r <= ldw; endcase end
      W: begin s <= F; ret <= ret + 1; if (!(ir.r.op inside {BR, ST}) && ir.r.rd != 0) x[ir.r.rd] <= r; pc <= ir.r.op == JAL || ir.r.op == BR && take ? pc + im : ir.r.op == JALR ? (a + im) & ~32'd1 : pc + 4; end
      default: s <= F; endcase end
endmodule
