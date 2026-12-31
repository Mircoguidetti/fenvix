// register renaming, SIZE wide: map table, bypass inside the group, free list as bits, checkpoints
module ren #(parameter W=SIZE, A=32, P=96, C=4)(input logic clk, rst_n, input logic [W-1:0] v, wr, input logic [W-1:0][4:0] s1, s2, d, input logic br, res, input logic [1:0] bi, ri, input logic [W-1:0] cv, input logic [W-1:0][6:0] cp, output logic rdy, output logic [W-1:0][6:0] p1, p2, pd, po);
  logic [A-1:0][6:0] map, mapn; logic [A-1:0][6:0] ck [C]; logic [P-1:0] fr, frn; logic [P-1:0] cf [C];
  always_comb begin mapn = map; frn = fr; pd = '0; rdy = 1'b1;
    for (int i = 0; i < W; i++) begin automatic logic f = 1'b0; p1[i] = mapn[s1[i]]; p2[i] = mapn[s2[i]]; po[i] = mapn[d[i]];
      if (v[i] && wr[i] && d[i] != 0) begin for (int p = 0; p < P; p++) if (frn[p] && !f) begin f = 1'b1; pd[i] = 7'(p); end if (f) begin frn[pd[i]] = 1'b0; mapn[d[i]] = pd[i]; end else rdy = 1'b0; end end
    for (int i = 0; i < W; i++) if (cv[i] && cp[i] < P) frn[cp[i]] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int a = 0; a < A; a++) map[a] <= 7'(a); fr <= {{(P-A){1'b1}}, {A{1'b0}}}; end
    else begin if (res) begin map <= ck[ri]; fr <= cf[ri]; end else if (rdy) begin map <= mapn; fr <= frn; end if (br) begin ck[bi] <= mapn; cf[bi] <= frn; end end
endmodule
