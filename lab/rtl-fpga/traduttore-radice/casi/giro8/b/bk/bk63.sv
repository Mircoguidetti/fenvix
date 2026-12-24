module bk63(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [7:0] q0_0, output reg [12:0] q0_1, output reg [32:0] q1_0, output reg [12:0] q1_1, output reg [69:0] c1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  byte x0_0;
  int x0_1;
  function [7:0] fv0(input [7:0] z); fv0 = z + x0_0; endfunction
  always @(posedge clk) begin begin if (k[22:15] <<  5) begin x0_1 =  $unsigned(k ^  x0_1) +  f; end end q0_0 <= - (13 <  a) +  byte'($unsigned(h)); x0_0[5:5] =  s3 <<  1; x0_0[6:6] >>>= f[d[2:0] +: 3] &  f; x0_0 =  ~| ((a <  g) <<  1); q0_1 <= fv0(c); begin if (k[d[2:0] +: 2] &&  'h2) begin x0_0 =  (e |  f) *  (s3 <=  a ^~  s3[1:1]); end else begin x0_1 =  {PS}; end end end
  reg signed [6:0] x1_0;
  always @(negedge clk) begin q1_1 <= x1_0; begin if (e) begin begin if ((d[c +: 4] ? e :  PU) <<  7 ==  ((a &&  a) &  $unsigned(a))) begin x1_0 |= k; x1_0 =  $unsigned(6) ? int'(h) :  ~& k[28]; end end end end q1_0 <= x1_0 ^~  x1_0 |  (e[c[2:0]] ^~  c[3:3]) %  5; case (d[7:5]) 5: begin x1_0[4] &= e[7:6] ==  (e &  f); end default: begin x1_0 =  ~ (k ||  e) <<  (g *  e[c[2:0]] ^  $signed(c[2:1])); x1_0 =  '1; end endcase end
  reg [69:0] w1; logic signed [30:0] wt1; always_comb begin wt1 = e[7:6] ||  f; w1 = (d[7:7] ==  f) /  8; begin begin w1 =  e &  wt1; end w1 =  - (~ s3); begin if (~^ (k >=  wt1 >  1)) begin wt1[24] =  ! a +  (d ? b &&  d :  unsigned'(s3)); w1[53] =  w1[d[2:0] +: 2] >=  5'b11001; end else begin wt1 =  g; end end end begin if ((k ~^  h[10:10]) /  7 >>>  2) begin wt1 >>= b <  b &  wt1[23:3] %  1 *  (a ^  h); end end end
  always @(posedge clk) c1 <= w1;
endmodule
