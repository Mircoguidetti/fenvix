package vm; typedef struct packed { logic [8:0] asid; logic [26:0] vpn; logic [1:0] lvl; logic g, v; } tag_t; typedef struct packed { logic [43:0] ppn; logic d, a, u, x, w, r; } pte_t; typedef union packed { logic [49:0] raw; pte_t f; } pu; endpackage
module t import vm::*; #(parameter E = 4)(input clk, rst, input [38:0] va, input [8:0] asid, input fl, input up, input tag_t ut, input pte_t ud, input wr, usr, output logic hit, flt, output logic [55:0] pa);
  tag_t tg [E]; pu d [E]; logic [E-1:0] m; logic [$clog2(E)-1:0] rp, ix; pu s;
  generate for (genvar i = 0; i < E; i++) begin : c wire [2:0] vm_; for (genvar l = 0; l < 3; l++) begin : lv assign vm_[l] = tg[i].vpn[9*l +: 9] == va[12+9*l +: 9] || l < tg[i].lvl; end assign m[i] = tg[i].v & &vm_ & (tg[i].g || tg[i].asid == asid); end endgenerate
  always_comb begin ix = 0; for (int i = E-1; i >= 0; i--) if (m[i]) ix = i; hit = |m; s = d[ix]; pa = {s.f.ppn, va[11:0]}; case (tg[ix].lvl) 1: pa[20:12] = va[20:12]; 2: pa[29:12] = va[29:12]; default: ; endcase flt = hit && (wr && !(s.f.w && s.f.d) || !s.f.a || usr != s.f.u); end
  always_ff @(posedge clk) if (rst) begin rp <= 0; for (int i = 0; i < E; i++) tg[i].v <= 0; end else begin if (fl) foreach (tg[i]) begin if (asid == 0 || tg[i].asid == asid && !tg[i].g) tg[i].v <= 1'b0; end else if (up) begin tg[rp] <= ut; d[rp].f <= ud; rp <= rp + 1; end end
endmodule
