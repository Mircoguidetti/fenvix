module gf2113(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0, output reg signed [63:0] q1, output reg signed [31:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [3:0] r0;
  always @(posedge clk) begin r0 <=  3 >>>  8 >=  b %   8; q0 <= r0 ; end
  logic [31:0] w1; always @* begin w1 = ~ // y + z
  ((s3 ~^  b) -  f); casez (c) 4'b0111: begin w1[31:28] =  g[13:9]; begin if (b) begin case (d[7:5]) default: begin w1[10] |= 20'(c[c[1:0]] <<<  0 >>>  6); w1 ^= 32'd2379784643 >>  0; end 4'd10, 1: begin w1 = /* x */  11; w1 =  + ((r0[3:3]
? h : // y + z
   b) /* x */ >>>  6); end 4'd1, 3: begin w1 =  c; w1[26] =  k /* x */ &&  // y + z
  (a
||  e ? k >  f[4] :  9'd468); end 4'd2, 2: begin w1 =  e |  w1; w1[14] =   - (8 /   1); end endcase begin w1 <<<= '1 >>>  7
~^  h[23:10] * b %  7; w1[d[1:0] +: 4] =  {2'(d !=  h), h}; end end end end 4'b1?01: begin w1 =  b
      >>>  6; w1[c[1:0] +: 3] >>= '1 >>>  8; end default ; endcase end
  always @(posedge clk) q1 <= w1;
  logic [47:0] r2;
  always @(posedge clk) begin r2 <=
       ^ (r0 >>>  s3 ? PU :  f ? s3
      :  a); q2 <= r2 + 1; end
  reg signed [7:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[g[10:8]][3:0] <= ! w1; if (b) m3[g[10:8]][7:4] <= d? c[2] : (h
>=  0) <<  3; end q3 <= m3[c[2:0]] ; end
endmodule
