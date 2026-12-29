module lzc #(parameter int W=16, localparam int CW=$clog2(W+1)) (input logic [W-1:0] x, output logic [CW-1:0] n, output logic z);
  always_comb begin n = CW'(W); for (int i=0;i<W;i++) if (x[i]) n = CW'(W-1-i); end
  assign z = ~|x;
endmodule
module bf16_add (input logic clk, input logic vin, input logic [15:0] a, b, output logic vout, output logic [15:0] y);
  typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t;
  bf_t fa, fb, big, sml; logic [10:0] mb, ms, msh; logic sticky; logic [7:0] d; logic [11:0] sum; logic v1, sgn, eff;
  logic [7:0] e1; logic [11:0] s1; logic sg1, nan1, inf1, st1; logic [3:0] lz; logic z;
  assign fa = a; assign fb = b;
  always_comb begin
    if (fa[14:0] >= fb[14:0]) {big, sml} = {fa, fb}; else {big, sml} = {fb, fa};
    d = big.e - sml.e; mb = {|big.e, big.m, 3'b0}; ms = {|sml.e, sml.m, 3'b0};
    msh = d > 11 ? '0 : ms >> d;
    sticky = 1'b0;
    for (int i = 0; i < 11; i++) if (i < int'(d)) sticky |= ms[i];
    eff = big.s ^ sml.s;
    sum = eff ? {1'b0, mb} - {1'b0, msh} - 12'(sticky) : {1'b0, mb} + {1'b0, msh};
  end
  always_ff @(posedge clk) begin
    v1 <= vin; if (vin) begin e1 <= big.e; s1 <= sum; sg1 <= big.s; st1 <= sticky; nan1 <= (&fa.e & |fa.m) | (&fb.e & |fb.m) | (&fa.e & &fb.e & eff); inf1 <= &fa.e | &fb.e; end
  end
  lzc #(.W(12)) u_lz(.x(s1), .n(lz), .z(z));
  logic signed [9:0] en; logic [11:0] norm; logic [8:0] r;
  always_comb begin
    norm = s1 << lz; en = $signed({2'b0, e1}) + 10'sd1 - $signed({6'b0, lz});
    r = {1'b0, norm[11:4]} + 9'(norm[3] & (norm[4] | |norm[2:0] | st1));
    if (nan1) y = 16'h7fc0; else if (inf1) y = {sg1, 8'hff, 7'h0};
    else if (z || en <= 0) y = {sg1, 15'h0};
    else if (en + $signed({9'b0, r[8]}) >= 255) y = {sg1, 8'hff, 7'h0};
    else y = {sg1, 8'(en + 10'(r[8])), r[8] ? r[7:1] : r[6:0]};
  end
  assign vout = v1;
endmodule
