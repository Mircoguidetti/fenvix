//C i04 clk=2
// VLIW-like sequencer: program memory with write port, loops stack with structs, decoded fields through package functions, predicate file, scoreboard of N counters
package sq; typedef enum logic [2:0] {NOP, SETL, LOOP, JMP, ISS, WAITT, SETP, HALT} o_e; typedef struct packed { o_e op; logic [2:0] p; logic pn; logic [3:0] u; logic [12:0] im; } i_t; typedef struct packed { logic [7:0] pc; logic [12:0] n; } lp_t; endpackage
module i04 import sq::*; #(parameter N = 16)(input clk, rst_n, go, input iw, input [7:0] ia, input i_t id, input [N-1:0] dn, input ext, output logic [N-1:0] is, output logic [12:0] im, output logic halted, output logic [7:0] pc, output logic [7:0] pr);
  i_t im_ [256], ir; lp_t [3:0] st; logic [1:0] sp; logic [2:0] cnt [N]; logic v, stall, tk; logic [7:0] nx; 
  always_comb begin stall = 0; tk = 0; nx = pc + 1; if (v) case (ir.op) WAITT: stall = cnt[ir.u % N] != 0; ISS: stall = &cnt[ir.u % N]; LOOP: if (st[sp - 2'd1].n != 0) begin tk = 1; nx = st[sp - 2'd1].pc; end JMP: if (pr[ir.p] ^ ir.pn) begin tk = 1; nx = ir.im[7:0]; end default: ; endcase end
  always_ff @(posedge clk) if (iw) im_[ia] <= id;
  always_ff @(posedge clk) if (!stall) ir <= im_[pc];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc <= 0; v <= 0; sp <= 0; halted <= 1; pr <= 8'h01; is <= '0; im <= '0; st <= '0; for (int i = 0; i < N; i++) cnt[i] <= 0; end else begin
    is <= '0; for (int i = 0; i < N; i++) if (dn[i] && cnt[i] != 0) cnt[i] <= cnt[i] - 1;
    if (halted) begin v <= 0; if (go) begin halted <= 0; pc <= 0; sp <= 0; end end else if (!stall) begin v <= ~tk; pc <= nx;
      if (v) unique case (ir.op) SETL: begin st[sp] <= '{pc: pc, n: ir.im}; sp <= sp + 1; end LOOP: if (tk) st[sp - 2'd1].n <= st[sp - 2'd1].n - 1; else sp <= sp - 1; ISS: if (pr[ir.p] ^ ir.pn) begin is[ir.u % N] <= 1; im <= ir.im; if (!dn[ir.u % N] || cnt[ir.u % N] == 0) cnt[ir.u % N] <= cnt[ir.u % N] + 1; else cnt[ir.u % N] <= cnt[ir.u % N]; end SETP: pr[ir.p] <= ir.im[0] ? ext : ^(pr & ir.im[8:1]); HALT: begin halted <= 1; v <= 0; end default: ; endcase end end
endmodule
