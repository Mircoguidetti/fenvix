module gf102(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [63:0] q0, output reg signed [7:0] q1, output reg [3:0] q2, output reg [12:0] q3, output reg signed [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [11:0] r0;
  always @(posedge clk) begin r0 <=  ~ (g[11] -  h[d[2:0] +: 1]); q0 <= r0 ^ d; end
  bit signed [9:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PU; else begin begin if (g) begin begin if ((s3 >  {e, 10'(h), 10'(c)}) <<  /* x */ 6) begin r1[8:8] <=  (g >= 	(g &  e)) +  (13 >>>  a); end end begin r1 <=  e ? c :  r0; r1 <=  (h[c +: 2] <  e) >>>  8 ===  k; end end else begin r1[0] <=  (a >=  h) *  (~^	f +  /* x */ (b >>> 6)); case ({a, b}) -3: begin r1[9:4] <=  (g[15:12] ? s3 :  f[12]) ? d ==   e :
 s3 // y + z
  >>  8 >>  7; end default: begin r1 <=  {r0} +  ((d[3:3] >=  b) -  a); r1 <=  ($unsigned(e) | 	h[29:24] << 
9) ~^ 	(~^  g ? r0 :  e>>>  a); end endcase end end end
  always @(posedge clk) q1 <= r1;
  reg signed [3:0] m2 [0:7]; always @(posedge clk) begin if (s3 <<  5) m2[s3] <= $unsigned(r0 ^~  b ~^  b); q2 <= m2[c[2:0]] ; end
  reg [31:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]][15:0] <= g ? a :  d ||  // y + z
  k; q3 <= m3[s3] * d; end
  logic [7:0] w4; always_comb begin w4 = d[7:6] ~^  d &&  g; w4[7:7] += h; w4[7:2] >>= ((r0[4:4] /* x */ ||  d) & 	w4) >  d %  16; end
  always @(posedge clk) q4 <= w4;
endmodule
