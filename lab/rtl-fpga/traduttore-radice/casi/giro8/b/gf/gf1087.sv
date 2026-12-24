module gf1087(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [0:0] q1, output reg [0:0] q2, output reg [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  int unsigned r0 = 0;
  always @(posedge clk) begin begin begin if ((b ||  a !=  32'd2634955005) <<  7) begin begin if ((b +  h) %  5) begin r0 <=  (s3 >>  5 <  h[d[2:0] +: 3]) + s3; end else begin r0[c[1:0] +: 2] <=  2'sh3 >  f ==  h; r0 <=  (| g <=  a /* x */ / 4'sd5)
<<  3; end end end end begin if (~ ((g[d[3:0]]
      &&  1'b0) /  4'sd5)) begin begin if ((k /* x */ &&  e[5:0] ^~  /* x */ e) !=  + g[d[3:0]]) begin r0[22:22] <=  a >> 
      0
      ^~  k; r0 <=  k; end end r0 <=  13 >>  2; end end end q0 <= r0 + 1; end
  int unsigned r1;
  always @(posedge clk) begin casex (c[1:0]) 2'bx0: begin r1 <= {1{PU}}; end 2'b?x: begin casex (d[7:5]) 3'b???: begin begin r1 <=  & e; r1[31:26] <=  $signed(r0); end end 4'd0, 2: begin r1[26] <=  (k
      >  (d[5] ? e :  g[d[3:0]])) *  (k[23:13] <=  b); end endcase begin if (! s3) begin r1 <= (s3 >=  (b !=  s3)) /* x */ +  e[4:4]; end end end 2'bx0: begin r1 <=   {4{PS}}; r1 <=  f %  4; end -2: begin begin if (~^ b - 	$unsigned(4'b1010)) begin begin if ({PU, g} ? s3 : /* x */  e[d[7:5]]) begin r1 <=
       g *  r0; r1[22] <=  ~^ k; end end end else begin begin if (c[c[1:0]]) begin r1[c[1:0] +: 4] <=  ^ d <<<  0 ^  r0; r1[13:8] <=  $signed(h) -  ^ 'h70893c73; end else begin r1 <=  b; end end end end begin begin r1 <=  s3[2] <<  0; r1[27:26] <=  (h ? f[5:5] :  k) ^ ($unsigned(b) ? b :  h -  r0); end r1 <=  ^ (e[s3]
      ? s3[2:1] *   s3[2:2] :  r0 |  f); r1[31:2] <=  g ==  9'(f) &  (a ? g :  3'b101) <<<  5; end end default: begin begin if ({4'(~^ (s3 >= e)), PU}) begin r1[6] <=
       ^ (4'(k[16]) |  /* x */ s3); end end r1 <=  h[d[4:0]] ? g :  !
(g ? s3[0:0] :  16'sh695); end endcase q1 <= r1 ; end
  always @(posedge clk) begin : b2 automatic int t2_0 = (d ? r1[d[4:0]] :  b) *  a +  c; automatic logic [7:0] t2_1 = s3; automatic logic signed [2:0] t2_2 = 5'b1110 <=  s3; begin if (c) begin t2_2[2:2] =	 4'd6 <<  0 >=  // y + z
  (k[31:27] !=  e[6:2]); t2_0[d[1:0] +: 3] =  c
      %  5'd9; end else begin t2_0 =  r0[23:8]; end end t2_2 -= (b ~^  16) <  k |  /* x */ ((h[16:9]  ? 12 // y + z
  :  s3) ? t2_0[20:16] <=  9 :  a <<<  f); t2_0[31:18] <<<= r1; begin t2_2 <<<= c; end q2 <= ~ (t2_1 ~^  t2_0 % 	16) ; end
  always @(negedge clk) q3 <= ~& ((f >>> 	7) +  (f[a +: 3] ? k :  d));
endmodule
