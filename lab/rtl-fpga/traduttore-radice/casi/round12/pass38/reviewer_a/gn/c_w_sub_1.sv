//C clk=2

module c_w_sub_1_c_ff #(parameter W=4, I=0, B=0)(input ck, input [W-1:0] d, output reg [W-1:0] q); if (I) initial q = I; if (B) always @(posedge ck) q = d; else always @(posedge ck) q <= d; endmodule
module c_w_sub_1_c_ffr #(parameter W=4, P=0, V=0)(input ck, rn, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= V; else if (P) q <= d; else q <= q + d; endmodule
module c_w_sub_1_c_lat #(parameter W=4)(input g, input [W-1:0] d, output reg [W-1:0] q); always_latch if (g) q = d; endmodule
module c_w_sub_1_c_icg(input ck, en, output g); reg l; always @(ck or en) if (!ck) l <= en; assign g = ck & l; endmodule
module c_w_sub_1_c_div #(parameter K=1, B=0)(input ck, output reg o); reg [2:0] c; initial begin c = 0; o = 0; end if (B) always @(posedge ck) begin if (c == K) begin c = 0; o = ~o; end else c = c + 1; end else always @(posedge ck) if (c == K) begin c <= 0; o <= ~o; end else c <= c + 1; endmodule
module c_w_sub_1_c_mix #(parameter W=4, M=0)(input [W-1:0] a, b, input s, output reg [W-1:0] y, output reg z); if (M==1) initial begin y = 1; z = 1; end always @* begin z = 0; case (M) 0: y = s ? a : b; 1: begin y = a; if (s) {z, y} = a + b; end 2: begin y = b; for (int i = 0; i < W; i++) if (a[i] & s) y[i] = ~y[i]; z = ^y; end default: begin y = '0; if (a > b) begin y = a - b; z = s; end end endcase end endmodule
module c_w_sub_1_c_mem #(parameter W=4, B=0)(input ck, we, input [1:0] wa, ra, input [W-1:0] d, output [W-1:0] q); reg [W-1:0] m [0:3]; if (B) initial for (int i=0;i<4;i++) m[i] = i; always @(posedge ck) if (we) m[wa] <= d; assign q = m[ra]; endmodule
module c_w_sub_1_c_sync(input ck, rn, d, output q); reg [1:0] s; always @(posedge ck, negedge rn) if (!rn) s <= 0; else s <= {s[0], d}; assign q = s[1]; endmodule
module c_w_sub_1(input clk, input rn, input [3:0] a, b, input s, e, output [3:0] o_v2, output [3:0] o_v3, output o_g0, output o_g1);
 wire [3:0] v2;
 wire [3:0] v3;
 wire g0; c_w_sub_1_c_div #(0,0) u0(clk, g0);
 wire g1; c_w_sub_1_c_div #(2,0) u1(g0, g1);
 c_w_sub_1_c_mem #(4,1) u2(g1, 1'b1, a[1:0], b[3:2], a, v2);
 c_w_sub_1_c_ff #(4,0,0) u3(~clk, b, v3);
 assign o_v2 = v2; assign o_v3 = v3; assign o_g0 = g0; assign o_g1 = g1;
endmodule
