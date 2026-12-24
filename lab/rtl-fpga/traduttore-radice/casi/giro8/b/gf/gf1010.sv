module gf1010(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [7:0] q1, output reg signed [63:0] q2, output reg [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [11:0] r0;
  always @(posedge clk) begin begin if ({e}) begin begin if (+ ('0 >  (k ? f[s3 +: 4] : /* x */  h))) begin casez (c[1:0]) 3'd5, 0: begin r0 <= /* x */  PI; end 2'd2: begin r0[3] <= // y + z
   PI ? a :  $signed(| b); end endcase end else begin casez (c) 4'b0100: begin r0 <=  $signed(e); r0[11:6] <=  a >>  7; end default: begin r0[10:7] <=  h[15:11] ^~ 
      + (h >>  8); end endcase end end begin if (+ f ^  // y + z
  a) begin begin r0 <=  b >=  (17 &&  s3); r0[11:1] <=  $unsigned(signed'(c[0])) ===   k; end end else begin casez (d[7:5]) 3'b101: begin r0 <=  ~^ k ~^ 
f[11:7] ||  e |  /* x */ e === 
      e; r0 <=  (h[29:16] ? f[12:10] ||  '1 :  + PI) - ((1'sh0 ? h :  d) <<  f); end -1: begin r0 <=  ! 1'b1 +  ({e, k[17], b} >>> 3); r0 <=  ~& (a >=   d); end -2: begin r0 <=  a
      <<  4 ^~  a; r0 <=  ({f[10], c} << 	5) +  h; end default: begin r0[10] <=
 $signed('0 ^~  g[d[3:0]]) ^~  d; r0[0] <=  (~ b ~^  c) &  d >>  1; end endcase end end end else begin r0 <=  | 8'd66 <<  1; end end q0 <= r0 ; end
  logic [2:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 1; else begin if ($signed({h[d[4:0]], r0, d})
      >>>  0) begin r1 <=  ! (19 ===  e); end end
  always @(posedge clk) q1 <= r1;
  reg [69:0] r2 = 0;
  always @(posedge clk) begin begin if (f) begin r2 <=  {PU, f}; end end q2 <= r2 ^ d; end
  reg [15:0] m3 [0:7]; always @(posedge clk) begin if (a >>  s3) m3[c[2:0]] <= $unsigned(14 <  + r0); q3 <= m3[s3] ; end
endmodule
