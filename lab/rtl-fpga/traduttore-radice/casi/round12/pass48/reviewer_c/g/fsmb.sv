// command processor: big opcode case with structs unpacked from a 128 bit word, loops, scoreboard of tokens
package i_pkg; typedef enum logic [5:0] {NOP, MOV, LDI, ADD, SUB, MUL, SHL, SHR, AND_, OR_, XOR_, BR, BZ, LD, ST, SYNC, WAIT, LOOP, END_, CONV, POOL, MATM, ACT, DMA} op_e;
  typedef struct packed { op_e op; logic [4:0] rd, ra, rb; logic [2:0] dep; logic [7:0] fl; logic [31:0] imm; logic [63:0] ext; } ins_t; endpackage
module t import i_pkg::*; #(parameter NR = 32, NU = 5) (input logic clk, rst_n, input ins_t ins, input logic iv, output logic ir, output logic [15:0] pc, input logic [NU-1:0] ud, output logic [NU-1:0] uv, output logic [127:0] ux, output logic mv, mw, output logic [31:0] ma, md, input logic mr, input logic [31:0] mq, input logic mqv, output logic halt);
  logic [31:0] rf [NR]; logic [NU-1:0][3:0] tok; logic [31:0] a, b, y; logic we, st; logic [3:0][15:0] lc, ls; logic [1:0] lp; logic pend; logic [4:0] prd; typedef enum logic [1:0] {RUN, MEM, HLT} s_e; s_e s;
  assign a = ins.ra == 0 ? '0 : rf[ins.ra], b = ins.fl[0] ? ins.imm : ins.rb == 0 ? '0 : rf[ins.rb];
  always_comb begin y = '0; we = 1'b0; st = 1'b0; uv = '0; ux = {ins.ext, b, a}; mv = 1'b0; mw = 1'b0; ma = a + ins.imm; md = b;
    if (iv && s == RUN) unique case (ins.op) NOP: ; MOV: begin y = a; we = 1; end LDI: begin y = ins.imm; we = 1; end ADD: begin y = a + b; we = 1; end SUB: begin y = a - b; we = 1; end MUL: begin y = a * b; we = 1; end SHL: begin y = a << b[4:0]; we = 1; end SHR: begin y = ins.fl[1] ? 32'($signed(a) >>> b[4:0]) : a >> b[4:0]; we = 1; end AND_: begin y = a & b; we = 1; end OR_: begin y = a | b; we = 1; end XOR_: begin y = a ^ b; we = 1; end
      LD: begin mv = 1; st = !mr; end ST: begin mv = 1; mw = 1; st = !mr; end SYNC: st = tok != 0; WAIT: for (int u = 0; u < NU; u++) if (ins.dep == u && tok[u] != 0) st = 1; CONV, POOL, MATM, ACT, DMA: begin uv[3'(ins.op - CONV)] = 1; if (tok[3'(ins.op - CONV)] == '1) begin st = 1; uv = '0; end end BR, BZ, LOOP, END_: ; default: st = 0; endcase end
  assign ir = s == RUN && !st;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= RUN; pc <= '0; tok <= '0; lp <= '0; lc <= '0; ls <= '0; halt <= 0; prd <= '0; for (int i = 0; i < NR; i++) rf[i] <= '0; end else begin
    for (int u = 0; u < NU; u++) tok[u] <= tok[u] + 4'(uv[u]) - 4'(ud[u] && tok[u] != 0); if (we && ins.rd != 0) rf[ins.rd] <= y;
    case (s) RUN: if (iv && !st) begin pc <= pc + 1; case (ins.op) BR: pc <= 16'(a + ins.imm); BZ: if (a == 0) pc <= ins.imm[15:0]; LOOP: if (ins.fl[2]) begin lp <= lp + 1; lc[lp] <= b[15:0]; ls[lp] <= pc + 1; end else if (lc[lp - 2'd1] > 1) begin lc[lp - 2'd1] <= lc[lp - 2'd1] - 1; pc <= ls[lp - 2'd1]; end else lp <= lp - 1; LD: begin s <= MEM; prd <= ins.rd; end END_: begin s <= HLT; halt <= 1; end default: ; endcase end
      MEM: if (mqv) begin if (prd != 0) rf[prd] <= mq; s <= RUN; end default: ; endcase end
endmodule
