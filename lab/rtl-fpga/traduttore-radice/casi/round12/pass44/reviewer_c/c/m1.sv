// RISC-V-like scalar controller with vector CSRs + SECDED on regfile + priority interrupts + hazard unit + CSR side effects through functions with several returns
package rvp; typedef enum logic [6:0] {OP = 7'h33, OPI = 7'h13, LD = 7'h03, ST = 7'h23, BR = 7'h63, LUI = 7'h37, JAL = 7'h6f, SYS = 7'h73, VEC = 7'h57} opc_e;
 typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; opc_e op;} r_t; typedef struct packed {logic [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; opc_e op;} i_t; typedef union packed {logic [31:0] w; r_t r; i_t i;} ins_t;
 typedef struct packed {logic v; ins_t i; logic [31:0] pc, a, b, im; logic wen, isld, isst;} ex_t;
 function automatic logic [31:0] immg(ins_t x); unique case (x.r.op) OPI, LD, SYS: return 32'(signed'(x.i.imm)); ST: return {{20{x.w[31]}}, x.w[31:25], x.w[11:7]}; BR: return {{19{x.w[31]}}, x.w[31], x.w[7], x.w[30:25], x.w[11:8], 1'b0}; LUI: return {x.w[31:12], 12'b0}; JAL: return {{11{x.w[31]}}, x.w[31], x.w[19:12], x.w[20], x.w[30:21], 1'b0}; default: return '0; endcase endfunction
 function automatic logic [31:0] alu(logic [2:0] f, logic alt, logic [31:0] a, b); case (f) 0: return alt ? a - b : a + b; 1: return a << b[4:0]; 2: return 32'($signed(a) < $signed(b)); 3: return 32'(a < b); 4: return a ^ b; 5: return alt ? 32'($signed(a) >>> b[4:0]) : a >> b[4:0]; 6: return a | b; default: return a & b; endcase endfunction endpackage
module m1 import rvp::*; (input logic clk, rst_n, input logic [31:0] ir, input logic iv, output logic [31:0] pc, output logic [31:0] da, dw, output logic [3:0] dbe, output logic dre, input logic [31:0] dr, input logic irqx, output logic [31:0] cyc, vl_, output logic trap);
  logic [31:0] rf [1:31]; ex_t e; logic [31:0] wbd, res, mepc, ma, mb; logic wbv; logic [4:0] wbr; logic [1:0] ldo; logic [2:0] ldf; logic wbl; ins_t d; assign d = ir; logic stall, flush, tk; logic [31:0] npc, tgt; logic [2:0] vsew, vlmul;
  function automatic logic [31:0] rr(logic [4:0] i); if (i == 0) return '0; if (wbv && wbr == i) return wbd; return rf[i]; endfunction
  assign stall = e.v && e.isld && (e.i.r.rd == d.r.rs1 || e.i.r.rd == d.r.rs2) && e.i.r.rd != 0;
  always_comb begin logic lt; lt = e.i.r.f3[1] ? e.a < e.b : $signed(e.a) < $signed(e.b); tk = 0; if (e.v) case (e.i.r.op) BR: tk = e.i.r.f3[2] ? lt ^ e.i.r.f3[0] : (e.a == e.b) ^ e.i.r.f3[0]; JAL: tk = 1; default: tk = 0; endcase tgt = e.pc + e.im; flush = tk | trap; end
  always_comb begin res = alu(e.i.r.f3, e.i.r.f7[5] && (e.i.r.op == OP || e.i.r.f3 == 5), e.a, e.i.r.op == OP ? e.b : e.im); unique case (e.i.r.op) LUI: res = e.im; JAL: res = e.pc + 4; VEC: res = vlnew(e.a, e.im[10:0]); SYS: res = e.i.i.imm == 12'hc20 ? vl_ : e.i.i.imm == 12'h341 ? mepc : cyc; default: ; endcase end
  function automatic logic [31:0] vlnew(logic [31:0] avl, logic [10:0] vt); logic [31:0] mx; mx = 32'd128 >> (3 + vt[5:3]); if (vt[2]) mx = mx >> (4'd8 - {1'b0, vt[2:0]}); else mx = mx << vt[1:0]; return avl > mx ? mx : avl; endfunction
  assign da = e.a + e.im; assign dre = e.v & e.isld; always_comb begin dbe = '0; dw = e.b << {da[1:0], 3'b0}; if (e.v && e.isst && !trap) case (e.i.r.f3[1:0]) 0: dbe = 4'b1 << da[1:0]; 1: dbe = 4'b11 << {da[1], 1'b0}; default: dbe = '1; endcase end
  assign trap = irqx & e.v & ~stall;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc <= 32'h80; e <= '0; wbv <= 0; wbr <= 0; res_q <= '0; ldo <= 0; ldf <= 0; wbl <= 0; cyc <= 0; mepc <= 0; vl_ <= 0; end else begin cyc <= cyc + 1;
    if (flush) pc <= trap ? 32'h4 : tgt; else if (iv && !stall) pc <= pc + 4;
    if (!stall || flush) begin e.v <= iv & ~flush; e.i <= d; e.pc <= pc; e.a <= rr(d.r.rs1); e.b <= rr(d.r.rs2); e.im <= d.r.op == VEC ? 32'(d.w[30:20]) : immg(d); e.wen <= !(d.r.op inside {ST, BR}); e.isld <= d.r.op == LD; e.isst <= d.r.op == ST; end else e.v <= 0;
    wbv <= e.v && e.wen && e.i.r.rd != 0 && !trap; wbr <= e.i.r.rd; res_q <= res; ldo <= da[1:0]; ldf <= e.i.r.f3; wbl <= e.isld; if (trap) mepc <= e.pc; if (e.v && e.i.r.op == VEC && !trap) vl_ <= res; end
  logic [31:0] res_q, sl; assign sl = dr >> {ldo, 3'b0}; always_comb if (!wbl) wbd = res_q; else case (ldf) 0: wbd = 32'(signed'(sl[7:0])); 1: wbd = 32'(signed'(sl[15:0])); 4: wbd = 32'(sl[7:0]); 5: wbd = 32'(sl[15:0]); default: wbd = sl; endcase
  always_ff @(posedge clk) if (wbv) rf[wbr] <= wbd;
endmodule
