module gf2067(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg signed [12:0] q1, output reg [63:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input [2:0] y); reg signed [8:0] t; t = e[s3 +: 3]; begin if ((a &  s3) // y + z
  >>>  9) begin begin if (s3 ? b :  y // y + z
  *  d) begin casex ({a, b}) default: begin t >>= ~& x ||  f; end 2'b10: begin t[1] =  f <<<  0 ~^  h ? t /* x */ :  g; end endcase end else begin t *= {t, k}; end end end else begin t =  |  (g- ~& x); t =
       s3 *  (b +  /* x */ a) ? ~&	c :  c; end end t[3] =  f[3:1] |  c[2:2]; t = // y + z
   PU; f0 = e ? $signed(b) :  20'(12 <  f[a +: 4]); endfunction
  reg [32:0] r0;
  always @(posedge clk) begin case (e[1:0] + 1) 0: begin casez (c[1:0]) 2'b00: begin r0[d[1:0] +: 3] <=  a
      ? k // y + z
  :  16'd11635; end default: begin case (c[1:0]) -3: begin r0 <=	 & (3'd4 & 
      h) *  (h
      >>>  7 ? f :  h); r0 <=  k /  5 <<  4; end endcase r0 <=  g &  (s3 +  f ? c :  ~^ 1'b0); end endcase end 3: begin r0 <=  $unsigned(g); end endcase q0 <= r0 ; end
  always @(negedge clk) q1 <= -  (a >=  k ===  (f ~^  d));
  logic [32:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else begin if (19 ||  (c ? k[36:27]
:  e)) begin r2[29:25] <=  h ? a :  (a || 
k) +  b; r2[30:16] <=  1'd1 /  2 +  (33'sh18a9b96ae	? h %  16 :  ~s3); end end
  always @(posedge clk) q2 <= r2;
  logic [2:0] r3 = 0;
  always @(posedge clk) begin begin begin if (h |  r2) begin begin r3 <=  s3[2]; end end else begin r3 <=  k[24:18]; case (d[7:5]) 3: begin r3[2:2] <=  (b |  e[6:6]) // y + z
  *  (s3 |  e); r3 <=  18 * 
((g[s3 +: 2] ? r0 :  r2) ^  b); end 4'd10, 0: begin r3 <=
 {h, s3}; end default: begin r3 <=  f[8:6]
*  s3 -  (r0 ^  32'd154738803); r3[2:2] <=  ~	r2 &  /* x */ {r2, e[c[2:0]], e[5:3]} ~^  b <  c; end endcase end end r3 <=  t5'({8'(d)}) <<  d[1:0]; end q3 <= r3 ^ d; end
endmodule
