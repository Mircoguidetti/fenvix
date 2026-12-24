module gf1168(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [31:0] q1, output reg [12:0] q2, output reg [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  byte r0;
  always @(posedge clk) begin begin if (& e[s3 +: 1]) begin begin if (e) begin r0[7:6] <=  (f <<<  7) +  (s3 |  e); end else begin begin r0 <=  e ==  {5'(32'sh51e6fd88), PU, f}; end end end casez (s3)  3'b?11: begin r0 <=  (a ? k :  $unsigned(c)) ? g[4] :  g[d[3:0]] &&  g ? h :  {s3, a}; end 3'b?01: begin case (c) -3: begin r0 <= c ? 2'd3 :  e; end -3: begin r0 <= /* x */  (e &&  f) &  '1; r0 <=  e; end 5'd8, 0: begin r0 <=  - a >>>  0 ? c  :  $unsigned($signed('h29172462)); end endcase begin r0[d[1:0] +: 4] <=
       2; r0 <=  c[3:3] <  s3 *  s3 !=  b; r0 <=  (f ? k
      <  f :  c !=  33'b10100101001111101101110110110110)~^  c; end end endcase end else begin r0[7:7] <=  h	>> 
a; end end q0 <= r0 + 1; end
  logic [15:0] w1; always @* begin w1 = 4'sh8/  8 *  d |  k; casex (c) 4'b1011: begin w1 >>>= '0 <<  3 /* x */ <<  0; end 4'b010?: begin w1 ^= c[1:1]
^~  f %  16; w1 <<<= f &  s3 <  8 ? b >=   g /  /* x */ 16 /* x */ :  ~^ 19; end 4'b1x?x: begin begin if (s3 <<  (s3[2] ||  9'(4'd15))) begin w1[d[1:0] +: 1] =  {k, k} *  g[14] -  s3; end else begin casex (d[7:5]) 3'b?00: begin w1[12:4] =  k ~^  r0; w1 =
       k +  (d !=  c) *  e; end endcase end end end 4'b0011: begin w1[11:5] *= g[d[3:0]] *  (d[7:7] == 	$signed(c[3:2])); begin if ($unsigned(~ d)) begin begin w1 =  f[c +: 4]; w1 =  {PU, a}; end end else begin w1 *= w1 *  9'(s3 ? r0 :  d); end end end default: begin w1[c[1:0] +: 4] =
 ! (g |  18); w1 =  {r0, s3, b}; end endcase begin casez (c[1:0]) default: begin begin if ({d, e}) begin w1[12:10] =  (32'shf7e07218 ? 19 :  w1) == 
      ((r0[7:5] ||  b) ===  g); end else begin w1 <<<= unsigned'(k[d[2:0] +: 3]); end end begin w1 >>= (f ^  a ==  k) %  4; w1 |= ~^ {g[9:9]}; end end 2'b?1: begin w1[15:5] <<<= $signed((b &  s3[2:2]) >=  /* x */ a); end 6: begin w1 =  $unsigned(r0 <  g) ==  r0[2]; w1[c[1:0] +: 2] =  (g[c] <  c) * d[2:1] ==  a %   3; end 2'b1?: begin w1 =  a ^  5'sh3 // y + z
  &&  (r0 /* x */ ? d :  2) ? g[a +: 3] |  e[6:0] ||  w1 :  h ^  w1; w1 =  f[12:12] ^~  ^
w1 &&  PN >>  6; end endcase w1 *= | f /  3'sd2; end end
  always @(posedge clk) q1 <= w1;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin m2[s3][3:0] <= $signed(a ? 3'd1 <<  9 // y + z
  :  e[c[2:0]]); q2 <= m2[h[2:0]] >>> 1; end
  always @(negedge clk) q3 <= '0;
endmodule
