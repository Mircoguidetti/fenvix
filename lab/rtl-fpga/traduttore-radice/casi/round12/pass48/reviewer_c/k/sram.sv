module sram #(parameter D = 64, W = 32, A = $clog2(D)) (input logic cka, ckb, cea, ceb, wea, input logic [W/8-1:0] bw, input logic [A-1:0] aa, ab, input logic [W-1:0] da, output logic [W-1:0] qa, qb); logic [W-1:0] m [D];
  always @(posedge cka) if (cea) begin if (wea) begin for (int i = 0; i < W/8; i++) if (bw[i]) m[aa][i*8 +: 8] <= da[i*8 +: 8]; end else qa <= m[aa]; end always @(posedge ckb) if (ceb) qb <= m[ab]; endmodule
module t #(parameter D = 64) (input logic clk, cs, sd, input logic [7:0] a, b, input logic we, input logic [3:0] bw, input logic [31:0] d, output logic [31:0] qa, qb);
  logic [3:0] sa, sb; logic [31:0] ra [4], rb [4]; logic [1:0] ha, hb; logic l, ck; always_latch if (~clk) l <= cs & ~sd; assign ck = clk & l; always_comb begin sa = '0; sb = '0; sa[a[7:6]] = cs; sb[b[7:6]] = cs & ~(we & (a == b)); end
  for (genvar i = 0; i < 4; i++) sram #(D) s (.cka(ck), .ckb(ck), .cea(sa[i]), .ceb(sb[i]), .wea(we), .bw, .aa(a[5:0]), .ab(b[5:0]), .da(d), .qa(ra[i]), .qb(rb[i]));
  always_ff @(posedge ck) begin ha <= a[7:6]; hb <= b[7:6]; end assign qa = ra[ha], qb = rb[hb]; endmodule
