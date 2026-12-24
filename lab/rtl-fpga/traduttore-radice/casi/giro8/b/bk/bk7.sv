module bk7(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0_0, output reg [12:0] q0_1, output reg [0:0] q1_0, output reg [0:0] q1_1, output reg [15:0] c1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [11:0] x0_0;
  always @(posedge clk) begin begin if ($signed(a)) begin begin if ($unsigned(a) >  b ~^  3'sh3 /  2 &  a) begin begin if ({c, h}) begin x0_0 >>= 9 ===  ^ (h |  b); end else begin x0_0 =  e; x0_0 =  d; end end end else begin x0_0 ^= e &&  - (e *  d); x0_0[11:9] >>>= | (e +  h[29:17] |  a); end end end end begin if ((a ~^  a) <<  0) begin x0_0[c[1:0] +: 2] &= {h, k, 2'(f)} <<  0 &&  s3; end else begin x0_0 =  PS; end end q0_0 <= ! b; q0_1 <= x0_0; end
  reg [31:0] x1_0 = 0;
  reg [0:0] x1_1 = 0;
  reg [69:0] x1_2;
  always @(negedge clk) begin q1_1 <= x1_2; q1_0 <= ({s3, g} ? 4'd1 :  k[28:22] ===  x1_0[1]) >  $unsigned(a ||  c[2:1]); case (d[7:5]) 6: begin x1_0 =  & (~^ g); x1_1 =  g >>  d ||  (c[c[1:0]] ? g[14:13] :  x1_2[57:46]) ~^  a; end default: begin x1_1 =  k; case (d[7:5]) -3: begin x1_1 =  x1_0[17:6] >=  c[2]; end 3'd4: begin casez (c) 4'b1??0: begin x1_1 =  ~ signed'(s3) >>>  6; x1_0[18] =  s3 %  2 +  (x1_1 ^~  h) !=  (h ? $unsigned(a) :  e ^~  h); end default: begin x1_0[d[1:0] +: 2] =  x1_1 |  e; x1_1 >>>= & 'h3; end endcase end 3'd1: begin x1_0 =  signed'(g[0]) &  (15 &  x1_1 &  ~ x1_1); end 4: begin x1_0 =  $signed(g); casez ({a, b}) 2'b11: begin x1_0[d[1:0] +: 3] &= (s3 >=  5'b1010 ? k :  f) *  (k[32:32] |  k); x1_0 |= x1_1 ~^  (f ^~  2'b1); end default: begin x1_0[31:31] -= 9'(4'(g[9:9]) !=  ('0 ? e :  d[7:5])); x1_2 =  3'd2; end endcase end default ; endcase end endcase x1_1 =  byte'({PS}); end
  logic signed [15:0] w1; logic [3:0] wt1; always @* begin wt1 = e +  s3 ||  c &&  e[2]; w1 = f; w1 =  unsigned'(32'd1462653508 !=  wt1 ===  f); w1[d[1:0] +: 1] &= PU ==  b ^~  wt1 /  7 +  h; end
  always @(posedge clk) c1 <= w1;
endmodule
