//C clk=2@0,ck=6@1 rst
module case_1044610236(input clk, ck, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [1:0] o_ca1hw, output [7:0] o_ca1y, output [1:0] o_ca1vw, output [31:0] o_ca1q, output [15:0] o_dm2ad, output [0:0] o_dm2ix, output [0:0] o_dm2dn, output [3:0] o_cg3r, output [15:0] o_dm4ad, output [0:0] o_dm4ix, output [0:0] o_dm4dn);
logic [3:0][2:0] ca1tag [4]; logic [3:0] ca1val [4]; logic [31:0] ca1dat [4][4]; logic [2:0] ca1pl [4]; logic [3:0] ca1h; logic [1:0] ca1hw, ca1vw; logic [1:0] ca1s; logic [2:0] ca1t; logic [31:0] ca1q; logic ca1we; logic [3:0] ca1be; logic [31:0] ca1d;
assign ca1s = 2'(a); assign ca1t = 3'(b); assign ca1we = f; assign ca1be = {4'((b | '1)), f}; assign ca1d = (30'(a) ^ 30'(a)); wire ca1hit = |ca1h;
always_comb begin ca1hw = '0; for (int w = 0; w < 4; w++) begin ca1h[w] = ca1val[ca1s][w] && (ca1tag[ca1s][w] == ca1t); if (ca1h[w]) ca1hw |= 2'(w); end ca1vw = {ca1pl[ca1s][0], ca1pl[ca1s][0] ? ca1pl[ca1s][2] : ca1pl[ca1s][1]}; for (int w = 0; w < 4; w++) if (!ca1val[ca1s][w]) begin ca1vw = 2'(w); break; end end
always_ff @(posedge clk or posedge rst) if (rst) for (int j = 0; j < 4; j++) begin ca1val[j] <= '0; ca1pl[j] <= '0; end else if ((((-8 / 5) <= (c >>> 3)) & b[4])) begin automatic logic [1:0] w = ca1hit ? ca1hw : ca1vw; if (!ca1hit) begin ca1val[ca1s][w] <= 1'b1; ca1tag[ca1s][w] <= ca1t; end ca1pl[ca1s][0] <= !w[1]; if (w[1]) ca1pl[ca1s][2] <= !w[0]; else ca1pl[ca1s][1] <= ~w[0]; end
for (genvar w = 0; w < 4; w++) begin : ca1g always_ff @(posedge clk) if (ca1we && ca1hw == w) for (int b = 0; b < 4; b++) if (ca1be[b]) ca1dat[w][ca1s][b*8 +: 8] <= ca1d[b*8 +: 8]; end
always_ff @(negedge ck) if (($signed(a) != b)) ca1q <= ca1dat[ca1hw][ca1s]; wire [7:0] ca1y = ca1q[{2'(2'(a)), 3'b000} +: 8];
typedef struct packed {logic [15:0] src; logic [7:0] len; logic [1:0] sz; logic irq, vld;} dm2t; dm2t dm2ds [2]; dm2t dm2cu; logic [0:0] dm2ix; enum logic [1:0] {dm2F, dm2X, dm2W} dm2st; logic [15:0] dm2ad;
always_ff @(posedge clk) begin if ((ca1q < ca1y)) begin case (2'(($signed((ca1y * ca1y)) | (c[3:3] & ca1y)))) 0: dm2ds[1'({4'((ca1y ^ ca1q)), f})].src <= 16'((a ^ ca1hw)); 1: dm2ds[1'(ca1q[21:11])].len <= $signed(c); 2: {dm2ds[1'(c)].sz, dm2ds[1'(((ca1vw[1] ? ca1q : (c * b)) & (ca1y[4:1] | (-18 * ca1q))))].irq} <= 6'(ca1hw); default: dm2ds[1'((a >>> 3))].vld <= 1; endcase end
 if (rst) begin dm2st <= dm2F; dm2ix <= '0; end else unique case (dm2st) dm2F: begin dm2cu <= dm2ds[dm2ix]; if (dm2ds[dm2ix].vld) dm2st <= dm2X; else dm2ix <= dm2ix + 1; end dm2X: begin dm2ad <= dm2cu.src; dm2cu.src <= dm2cu.src + (16'd1 << dm2cu.sz); dm2cu.len <= dm2cu.len - 1'b1; if (dm2cu.len <= 1) dm2st <= dm2W; end dm2W: begin dm2ds[dm2ix].vld <= 1'b0; dm2st <= dm2F; dm2ix <= dm2ix + 1'b1; end endcase end wire dm2dn = dm2st == dm2W && dm2cu.irq;
logic cg3l; always_latch if (!clk) cg3l <= ((ca1hit ? (ca1q >> 3) : $unsigned(8'd225)) == (c[2] ? ca1y : (ca1hit ? '1 : dm2ad))); wire cg3c = clk & cg3l;
logic [3:0] cg3r; always_ff @(posedge cg3c) if (rst) cg3r <= 0; else cg3r <= (a >> 3);
typedef struct packed {logic [15:0] src; logic [7:0] len; logic [1:0] sz; logic irq, vld;} dm4t; dm4t dm4ds [2]; dm4t dm4cu; logic [0:0] dm4ix; enum logic [1:0] {dm4F, dm4X, dm4W} dm4st; logic [15:0] dm4ad;
always_ff @(posedge cg3c) begin if (en) begin case (2'(($signed((ca1hit ? '1 : ca1q)) ^ dm2ad))) 0: dm4ds[1'(((^ca1q) ? ((10 & dm2ix) & (b - ca1q)) : 7'(dm2ad)))].src <= 16'({16'(((ca1hw * -16) << 3)), ca1y[1]}); 1: dm4ds[1'(4'sd2)].len <= (ca1hw - ~(a)); 2: {dm4ds[1'(($signed((b & ca1hw)) + $signed(ca1q[17:4])))].sz, dm4ds[1'($unsigned({4'((en ? a : a)), (ca1vw < dm2ix)}))].irq} <= {3'(((a + 0) - ca1hw)), ((^ca1q) & en)}; default: dm4ds[1'((ca1y >> 3))].vld <= 1; endcase end
 if (rst) begin dm4st <= dm4F; dm4ix <= '0; end else unique case (dm4st) dm4F: begin dm4cu <= dm4ds[dm4ix]; if (dm4ds[dm4ix].vld) dm4st <= dm4X; else dm4ix <= dm4ix + 1; end dm4X: begin dm4ad <= dm4cu.src; dm4cu.src <= dm4cu.src + (16'd1 << dm4cu.sz); dm4cu.len <= dm4cu.len - 1'b1; if (dm4cu.len <= 1) dm4st <= dm4W; end dm4W: begin dm4ds[dm4ix].vld <= 1'b0; dm4st <= dm4F; dm4ix <= dm4ix + 1'b1; end endcase end wire dm4dn = dm4st == dm4W && dm4cu.irq;
assign o_ca1hw = ca1hw;
assign o_ca1y = ca1y;
assign o_ca1vw = ca1vw;
assign o_ca1q = ca1q;
assign o_dm2ad = dm2ad;
assign o_dm2ix = dm2ix;
assign o_dm2dn = dm2dn;
assign o_cg3r = cg3r;
assign o_dm4ad = dm4ad;
assign o_dm4ix = dm4ix;
assign o_dm4dn = dm4dn;
endmodule
