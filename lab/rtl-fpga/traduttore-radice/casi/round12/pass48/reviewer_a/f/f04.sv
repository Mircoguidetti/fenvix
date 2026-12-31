interface bus #(int A = 8, D = 32)(input logic clk, rst_n); logic [A-1:0] aw, ar; logic [D-1:0] w, r; logic [D/8-1:0] st; logic awv, awr, wv, wr, bv, br, arv, arr, rv, rr; logic [1:0] b, rp;
 modport s(input clk, rst_n, aw, ar, w, st, awv, wv, br, arv, rr, output r, awr, wr, bv, arr, rv, b, rp); modport m(output aw, ar, w, st, awv, wv, br, arv, rr, input r, awr, wr, bv, arr, rv, b, rp); endinterface
module regs(bus.s i, output logic [3:0][31:0] o, input logic [31:0] sts); logic [7:0] a; logic ha, hw; logic [31:0] d; logic [3:0] s; wire go = ha & hw & (~i.bv | i.br); assign i.awr = ~ha, i.wr = ~hw, i.arr = ~i.rv | i.rr;
 always_ff @(posedge i.clk or negedge i.rst_n) if (!i.rst_n) begin ha <= 0; hw <= 0; i.bv <= 0; i.rv <= 0; o <= '0; i.b <= 0; i.rp <= 0; end else begin if (i.awv & i.awr) begin ha <= 1; a <= i.aw; end if (i.wv & i.wr) begin hw <= 1; d <= i.w; s <= i.st; end if (i.br) i.bv <= 0; if (go) begin ha <= 0; hw <= 0; i.bv <= 1; i.b <= a[7:4] == 0 ? 0 : 2; if (a[7:4] == 0) for (int k = 0; k < 4; k++) if (s[k]) o[a[3:2]][8*k +: 8] <= d[8*k +: 8]; end
  if (i.rr) i.rv <= 0; if (i.arv & i.arr) begin i.rv <= 1; i.rp <= 0; unique casez (i.ar) 8'h0?: i.r <= o[i.ar[3:2]]; 8'h10: i.r <= sts; default: begin i.r <= 0; i.rp <= 2; end endcase end end
endmodule
module t(input logic clk, rst_n, input logic [7:0] aw, ar, input logic [31:0] w, sts, input logic [3:0] st, input logic awv, wv, br, arv, rr, output logic [31:0] r, output logic awr, wr, bv, arr, rv, output logic [1:0] b, rp, output logic [3:0][31:0] o);
 bus #(8, 32) u(.*); assign u.aw = aw, u.ar = ar, u.w = w, u.st = st, u.awv = awv, u.wv = wv, u.br = br, u.arv = arv, u.rr = rr, r = u.r, awr = u.awr, wr = u.wr, bv = u.bv, arr = u.arr, rv = u.rv, b = u.b, rp = u.rp; regs x(.i(u), .o, .sts);
endmodule
