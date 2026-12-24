module gf1157(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [31:0] q1, output reg [12:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = (t <<<  8) %  1; t =  {4{PS}} ? 2'b11	: // y + z
   16'shc37 ||  x; t >>= d[5:4]; f0 = t[2] ? {PS, t, h} :  (a ==  t[4:4]) %  5'd9; endfunction
  always @(negedge clk) q0 <= g ? 32'd497173549
      *  a ? f : h >>> 0 :  d |  d
      ? d |  7 // y + z
  :
       d;
  reg signed [6:0] r1;
  always @(posedge clk) begin begin if (a) begin begin if ((11 ||  h) ==  8'sh44) begin begin if (g[c]) begin r1 <=  (a <=   g[4]) >>>  8 <  // y + z
  (e[0:0] ^~  ~ /* x */ f); end end end end end else begin case (s3) 5: begin r1[6:1] <=
       h >>>  0 !=  f; end 4'd7, 3: begin r1[6:6] <=  {1{a}}; r1[1:1] <=  k ? c[3:2] :  PU ==  k[20:14] ||  b; end 3: begin begin if (+ (16'd29820 >>  5 ^~  (f ? c :  g))) begin r1[2:1] <=  (32'd1380233042 ? f[d[2:0] +: 1] :  b) >  s3 ^  ~| (c ? h :  s3); r1[5:5] <=  $signed(f0(d[3], k || 
g)); end else begin r1 <=  ~| (k <<  (s3 >>  k)); r1 <=   (& // y + z
  1'd0 ~^  a) >=  (d[5:5] ^  e ^~ 
d); end end begin if ((g[12] &&  h[g[4:0]]) /* x */ ~^  h[26] +  h >>>  1) begin r1 <=  1'd1 *  (k >=  b); end else begin r1 <=
       ~^ (c <<<  9); r1 <=  {s3, PU, 1'(20'(s3) +  (3'd4 ~^  a))}; end end end default: begin case (s3) default: begin r1 <= PS <<<  4 ===   d -  k; end 3'd5: begin r1 <=  k[6]; r1[6:6] <=  $unsigned(f); end 3'd6: begin r1[5:1] <=  5'b10000; r1 <=  & (4'sh0 %  // y + z
  4)
<=  (f >  e ^~  b); end 0: begin r1[4:2] <=  (a	==  s3) -  (13 &&  k[39:19] -  9'd230); end endcase r1[2] <=  | ((h >>>  9) +  /* x */ s3[1:1]); end endcase end end q1 <= r1 + 1; end
  always @(negedge clk) q2 <= h;
  always @(posedge clk) begin : b3 automatic logic [6:0] t3_0 = {3{b}}; automatic logic [32:0] t3_1 = ~| k ||  f; automatic logic [32:0] t3_2 = ~^ (2'b1 ^~  (r1 ^~  b)); t3_0 =  9; t3_2[32:22] += t3_2[22] +  ({8'(h[11]), k} <<<  // y + z
  8); case (s3) 7: begin case (c) -3: begin t3_2 =  r1[3:3] ==   t3_2 %  5 <  (k <  f); end 3: begin casex (c)  -1: begin t3_1[7:6] =  ~& (d /  4'sd5)  ? $unsigned(k >>  6) :  f -  t3_2
*  g[12:9]; t3_0[1] =  - 20'(b); end endcase t3_2 =  k ? r1 :   + t3_1[28:0]; end 4'd6: begin begin if (b ^~  'h6) begin t3_2[30:10] &= k[38:27] %  16 ~^ 
(g[4:2] -  b ? s3 &&   d :  - s3); t3_1[16:16] += 12*  // y + z
  r1  === 	e <=  ('h4524f43c ~^  b); end end case (c) -3: begin t3_1 -= ~ (a + t3_0[5:1])
      /  7; t3_0 =  r1 >=  a; end 6: begin t3_0 >>>= {1'(t3_2[19:9])} ? c :  (a <<  6)
      %  4'sd5; end default: begin t3_1 = (r1 ==  k <<<  9) *  & /* x */ (33'sh1fec00eb1 |  t3_0); t3_2 *= t3_0[6:6] -  r1 ||  (t3_2[24:22] ^~  c[c[1:0]]	? e ? PI  :  1'd1 :  a); end endcase end 4'd15: begin t3_1[31] <<<= d ==  f0(r1[6:5], c); begin if ((g[6] ||  g[7:6]) && (e ^~  e[d[7:5]]) >=  $unsigned(d[6:3])) begin t3_0[1:1] =  {a, f} ? d[d[7:5]] ? ~^ d[c +: 4] :  a :  k
      ? f :  t3_2[15]; end else begin t3_0[0] -= a /* x */ <<<  k; t3_2[13:8] >>= k; end end end default: begin t3_2 =  8'b11000000^~  16'sh6303; end endcase end -1: begin t3_2[d[1:0] +: 2] =  int'(b); end 0: begin t3_0 -= ((11 ? d :  b)
||  b) <<  5; end default: begin t3_2[18:6] =  + (~| e[1] >  d); case (e[1:0] + 1) 1: begin t3_1 =  t3_1[20] ? t3_0 <<  4 :  2'd3 <<  2; t3_1 =  {d[6:1]}; end endcase end endcase q3 <= $signed(e[c[2:0]] *  t3_1[a +: 3]) ; end
endmodule
