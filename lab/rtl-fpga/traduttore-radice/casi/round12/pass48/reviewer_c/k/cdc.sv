interface hs_if #(parameter W = 16) (input logic ck, rn); logic v, r; logic [W-1:0] d; modport s (input ck, rn, v, d, output r); modport m (input ck, rn, r, output v, d);
  function automatic logic fire(); return v & r; endfunction endinterface
module cdc_hs #(parameter W = 16) (hs_if.s a, hs_if.m b); logic tg, ak; logic [1:0] t2, a2; logic tq; logic [W-1:0] h; assign a.r = tg == a2[1];
  always_ff @(posedge a.ck or negedge a.rn) if (!a.rn) begin tg <= 0; a2 <= 0; h <= 0; end else begin a2 <= {a2[0], ak}; if (a.v && a.r) begin tg <= ~tg; h <= a.d; end end
  always_ff @(posedge b.ck or negedge b.rn) if (!b.rn) begin t2 <= 0; ak <= 0; b.v <= 0; b.d <= 0; end else begin t2 <= {t2[0], tg}; if (b.v && b.r) b.v <= 0; if (t2[1] != ak && (!b.v || b.r)) begin b.v <= 1; b.d <= h; ak <= t2[1]; end end endmodule
module t (input logic ca, cb, rn, av, br, input logic [15:0] ad, output logic ar, bv, output logic [15:0] bd, output logic [7:0] na, nb);
  hs_if a (.ck(ca), .rn), b (.ck(cb), .rn); assign a.v = av, a.d = ad, ar = a.r, bv = b.v, bd = b.d, b.r = br; cdc_hs u (.a, .b);
  always_ff @(posedge ca or negedge rn) if (!rn) na <= 0; else if (a.v & a.r) na <= na + 1; always_ff @(posedge cb or negedge rn) if (!rn) nb <= 0; else if (b.v & b.r) nb <= nb + 1;
endmodule
