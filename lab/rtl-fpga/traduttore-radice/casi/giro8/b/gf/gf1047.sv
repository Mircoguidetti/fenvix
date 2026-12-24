module gf1047_c2 #(parameter N = 8, parameter signed [5:0] K = -11) (input clk, input signed [32:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = y - x;
endmodule
module gf1047(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [12:0] q1, output [15:0] q2, output reg signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [6:0] r0 = 1;
  always @(posedge clk) begin case (s3) 4'd1, 3: begin case (c) 5'd23, 0: begin casez (s3) 3'b110: begin r0[4:3] <=	 b; r0 <=  ~& 32'b100111011100001010100101100001 %  7; end 3'b?0?: begin r0[5] <=  d <  (f >= c) ? $unsigned(s3) :  f; r0 <= /* x */  1'b1; end -1: begin r0 <=  (3'b101 |  9 == 
d) >>  k +  e; r0[5] <=  10 >>>  0 !=  2'd1; end default: begin r0[4] <=  d >>>  1; r0 <=  20; end endcase end endcase end 5: begin r0 <=  $unsigned($unsigned('h1)); r0[4] <=  ~| h[d[2:0] +: 4] ==  h; end 3'd6: begin case (c) 5'd21, 0: begin begin if ((c[3:3] /  8 >  c <<<  32'd465636697) << 
      (h &  s3[2:2] ? 3'sh2 :  ~| e)) begin r0[6:6] <=  ~ d
+  (c <<<  1); end end end 5'd15, 1: begin begin r0 <=
       | 3'd3 *  (g ~^  a); r0[2:2] <=  20'(d[d[2:0] +: 1] ~^  k[d[2:0] +: 1] *  d); r0 <=  (~|  9'd282 ? d[d[7:5]] :  2'sh1)<<  4; end casez (e[1:0] + 1) default: begin r0 <=  ~| (- {12'(g[11:2])}); end 1: begin r0[6:4] <=  b >>>  // y + z
  9 ? (d ? h :   8'd65) /  1 :  e; r0 <=  h ? (h &  k) >  (b >  a):  a <<<  9 ==  e; end 2: begin r0 <=  {4{PU}} ~^  (a |  // y + z
  b) ||  d >=  f[6]; r0 <=  {e}; end 2: begin r0 <=  'h5 /  3; r0[5] <=  b <<  e; end 0: begin r0 <=  e /  5'd9; r0 <=  9'd399; end endcase end 0: begin case (d[7:5]) 3'd2: begin r0[2] <=  g ===  h; end 4'd2, 2: begin r0 <=  int'(b); r0 <=  ({b}
      ^  d) <<  ((h[31:31] ? 33'd140466939 :  c) !=  9'(a)); end 4'd7, 0: begin r0 <=  d[4:1] -  {c[c[1:0]], c[2:2]}; end 4'd13, 1: begin r0[6:6] <=  c; end default: begin r0 <=  | // y + z
  (8'b111 +  d) ? a :  e !=  (g ^  e[6:0]); end endcase end 1: begin r0 <=  5'd10; end endcase end 4'd13, 0: begin r0[6:6] <=  (4 ? b :  $signed(c)) &  h; begin if ((s3 ~^  h) ===  a) begin begin if (d /  16 ||  'h31129d76 +  e -  b) begin r0 <=  ~| c; end else begin r0 <= // y + z
   ~& (d && 	e) -  c[0]; r0 <=  (k[d[2:0] +: 1] |  c[c[1:0]]) %  4'sd5	-  $signed(~&  b); end end r0 <=
 'h6 <<  8; end end end endcase q0 <= r0 ; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin m1[s3] <= {1'(4'sh2), 7'(e), g[12]}; q1 <= m1[s3] * d; end
  wire [7:0] z2; wire [7:0] v2; assign q2 = {z2, v2};
  gf1047_c2 u2 (clk, ~^ e[7:7] <  (k[36:35] *  f ? d[a +: 3] :  k), ~| (b < 	(g
<  e[a +: 3])), z2, v2);
  byte unsigned w3; always_comb begin w3 = {2{b}} ? e[3:0] ^  k	:  c  === (g &  h); case (c[1:0]) default ; 2'd2: begin w3 =  b >>>  (g >>  h) / 	2; begin if (e[5:0] ||  k[c +: 2]) begin begin if ((t5'(w3[3:3])	? '0 &&  k[9] :
       c[3:3] &&  s3) >>  6) begin w3 <<<= {w3, PS, a}; end else begin w3[3] &= 11 ~^  w3; w3 =   a; end end end else begin w3[d[1:0] +: 4] =  {3{7'({PU})}} /* x */ >  (f |  e); end end end endcase end
  always @(posedge clk) q3 <= w3;
endmodule
