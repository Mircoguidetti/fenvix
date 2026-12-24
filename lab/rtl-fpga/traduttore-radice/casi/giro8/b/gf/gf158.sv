module gf158(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [63:0] q1, output reg [0:0] q2, output reg [63:0] q3, output reg [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [2:0] y); reg signed [8:0] t; t = g; t[6:1] <<= c[1]; f0 = y; endfunction
  reg signed [31:0] w0; always @* begin w0 = (d &&  d) +  (33'shb1ecd174 ? c :  19)
      >>  g; begin if ((a ||  (g[a +: 1] ? w0[d[4:0]] :  b)) ===  (g /  16 === 	k[17])) begin w0 |= k[39:34] &  (12 ? h <<<  5 :  b); end end w0 &= g; end
  always @(posedge clk) q0 <= w0;
  logic signed [0:0] r1 = 0;
  always @(posedge clk) begin begin if (k[24:6]  ^  (h /* x */ ? e
      <  w0 : // y + z
   c)) begin begin if (c) begin r1 <=  ~ (h +  k >=  (e &  a)); end else begin case (c[1:0]) 2'd0: begin r1 <=  $signed($unsigned(f &&  // y + z
  h)); r1 <=  (h ~^  f >>  3) >=  | // y + z
  33'sh250ff106 % 	4'sd5; end 2'd0: begin r1 <=  h *  (h[s3 +: 1] ||  7 ^  f[s3 +: 2]); r1 <=  g; end 1: begin r1 <=  e; r1 <=  s3 >>  5 &&  s3 %   2; end default: begin r1 <=  ~& (b >>  int'(a)); r1 <=  g <= 	(g /  7 && 
      b >>>  6); end endcase end end end else begin r1 <=  {PS} >>  8; end end q1 <= r1 + 1; end
  reg [3:0] m2 [0:7]; always @(posedge clk) begin begin if (a) m2[g[10:8]][1:0] <= r1
/  3; if (b) m2[g[10:8]][3:2] <= b ? e : // y + z
   r1
      *  w0; end q2 <= m2[c[2:0]] * d; end
  reg [7:0] m3 [0:7]; always @(posedge clk) begin m3[g[10:8]] <= g[5:5] %  1; q3 <= m3[s3] >>> 1; end
  reg signed [15:0] m4 [0:7]; always @(posedge clk) begin m4[d[2:0]][7:0] <= | (~^ s3 ^~ h); q4 <= m4[s3] ; end
endmodule
