// hierarchical clock gating with regfile per bank gated and data gate; synchronous reset through gated clock, two-phase latches pipeline
module icg_cell (input logic CK, E, SE, output logic Q); /*verilator no_inline_module*/ logic en_l; always_latch begin if (!CK) en_l = E | SE; end assign Q = CK & en_l; endmodule
module bankrf #(parameter int B = 4, D = 8, W = 32) (input logic clk, rst_n, te, input logic we, input logic [$clog2(B*D)-1:0] wa, input logic [W-1:0] wd, input logic [W/8-1:0] be, input logic [1:0] re, input logic [1:0][$clog2(B*D)-1:0] ra, output logic [1:0][W-1:0] rd, output logic [W-1:0] lp);
 logic ck_top /*verilator clocker*/; icg_cell t (.CK(clk), .E(we | |re), .SE(te), .Q(ck_top)); logic [B-1:0][W-1:0] bo [2];
 for (genvar b = 0; b < B; b++) begin : gb
  logic ck_b; icg_cell c (.CK(ck_top), .E(we && wa[$high(wa) -: $clog2(B)] == b), .SE(te), .Q(ck_b));
  logic [W-1:0] m [D];
  for (genvar w = 0; w < D; w++) begin : gw logic ck_w; icg_cell c (.CK(ck_b), .E(wa[$clog2(D)-1:0] == w), .SE(1'b0), .Q(ck_w));
   for (genvar y = 0; y < W/8; y++) begin : gy always_ff @(posedge ck_w or negedge rst_n) if (!rst_n) m[w][8*y +: 8] <= '0; else if (be[y]) m[w][8*y +: 8] <= wd[8*y +: 8]; end end
  for (genvar p = 0; p < 2; p++) assign bo[p][b] = m[ra[p][$clog2(D)-1:0]];
 end
 for (genvar p = 0; p < 2; p++) always_ff @(posedge ck_top) if (re[p]) rd[p] <= bo[p][ra[p][$high(ra[p]) -: $clog2(B)]];
 logic [W-1:0] l1, l2; always_latch if (clk) l1 = rd[0] ^ rd[1]; always_latch if (!clk) l2 = l1 + 1; assign lp = l2;
endmodule
