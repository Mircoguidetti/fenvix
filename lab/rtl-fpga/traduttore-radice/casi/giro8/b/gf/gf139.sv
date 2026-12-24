module gf139_c0 #(parameter N = 6, parameter signed [5:0] K = -20) (input clk, input [8:0] x, input [7:0] y, output reg [7:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = K + y;
endmodule
module gf139(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [15:0] q0, output reg [63:0] q1, output reg [3:0] q2, output reg [63:0] q3, output reg [3:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input signed [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = ! ((b &&  f) >>  1); t |= & g /* x */ /  7; if (a<<<  3) return {s3, PU, t}; return t; endfunction
  function automatic [3:0] f1(input signed [10:0] x, input signed [2:0] y); reg [8:0] t; t = - (e <  /* x */ c[1] // y + z
  !=  f); t =  x <<  9; begin if (& f >>>  8) begin t <<<= f; end else begin casex (c[1:0]) 2'b?0: begin t += ~ $unsigned(g); t[5:0] |= {a, f}; end -1: begin t =  {PS, e, d[2:1]}; t =  k <=  PI <=  d /  3'sd2; end default: begin t[8:5] <<<= (a /* x */ ? c :
       a) %  7 <=  ((b &  e[5:3]) != (x[d[2:0] +: 4] &  s3)); end endcase end end f1 = a; endfunction
  wire [7:0] z0; wire [7:0] v0; assign q0 = {z0, v0};
  gf139_c0 u0 (clk, h !=  (1'd0 +  3'sh6 ? d :  {d, s3[2:2]}), g >  a <  (1'd1 ||  2) ||  d, z0, v0);
  logic signed [7:0] r1;
  always @(posedge clk) begin r1 <=  (c[0] <=  /* x */ '1) %  8 &&  ~ (+ d); q1 <= r1 ; end
  logic [31:0] w2; always @(*) begin w2 = d; begin if ((d[4] <  h) %  2 ^~  f <=  h) begin begin w2 =  h; casex (d[7:5]) 3'd7: begin w2[d[1:0] +: 3] |= h; end -1: begin w2 =  r1 >>  2; w2 =  h <<  (k >>>  /* x */ (e <<  k)); end default ; endcase end w2[23] =  b >=  r1; end end casez (c[1:0]) -2: begin case (s3) 3: begin casez (e[1:0] + 1) 4: begin w2[27:10] =  16'd50105; end default ; endcase w2[15] =  k; end default: begin w2 =  (a <<<  1 &&  12) *  (g <= 	(b <  b)); begin if (PI) begin w2 =  s3 -  int'(k /  4); w2[d[1:0] +: 3] =  b ~^  |(r1[6:6] ~^  b); end end end endcase end default ; endcase end
  always @(posedge clk) q2 <= w2;
  reg signed [32:0] r3;
  always @(posedge clk) begin case (c) -1: begin case ({a, b}) -2: begin r3 <=   $signed(f) <<  4; r3 <=  $signed(d); end -1: begin begin if ((+ k ~^  c) *  // y + z
  ~^ (16'b1100000111000000 <=  r1)) begin r3 <=  a; end end begin if (f0(a -  f !=  + w2, e[s3 +: 2] ==  g &&  ~^ d)) begin r3[24:19] <=  ! (g ? w2[30:19] :  s3); r3 <=  (a ? $signed(s3) :  a) >>   1; end end end endcase end 6: begin casez (c[1:0]) 3'd5, 1: begin r3 <=  c[c[1:0]]	~^  (f &  16) ===  e; begin if (((d ? k	:  k) ? $unsigned(s3) :  s3[0:0]) // y + z
  &  c) begin r3 <=  h <=  f[10:7] |  c ||  a; end end end default: begin r3 <=  w2[23:13]; case (s3) default: begin r3[32:26] <=
 {h}; r3 <=  s3 |  // y + z
  w2 === 
      w2[d[4:0]]&&  ^ (-c[3]); end -1: begin r3 <=  b >>  (9'd285 &&  w2 ||  e); r3 <=
       {2{b}}; end 6: begin r3 <= // y + z
   {g, e}; r3 <=  $unsigned(d[s3]) +  (s3 >=  s3[2:0])  ^  $unsigned(s3[2:2]); end 5: begin r3 <=  a ? h < 
      ~& c :  ~ (f ^~  a); r3 <=  ('h1 ? k[32:10] :	 8) &&  w2 -  g[14:10] |  k; end endcase end endcase begin if (a >  // y + z
  (32'shaf034107 ? 2'd2 :  d) ? h[9] // y + z
  >>  (PS ||  5'd25) :  b) begin r3 <=  (g[2] ==  '0 |  b) <<  0; end else begin r3 <=
 {1{PS}}; end end end 4'd15: begin casez (d[7:5]) 3'b010: begin begin r3 <=  r1 <<  4; end end 3'b11?: begin begin if (h[12:4] >  f <<<  8) begin r3[23] <=
       & f; r3 <=  c; end else begin r3[29:26] <=  9'd405 ? {PS, e[6], 3'(PS)} :  b; end end end 3'b1?0: begin begin if ({f, 8'(c)} ===  b) begin r3 <=  d; end end begin r3 <=  b; end end default: begin casez (d[7:5]) -2: begin r3 <=  f1(k[12], s3); r3[18:7] <= /* x */  | (k >>>  18 <  f); end 3'd0: begin r3 <=  & 16'shcafd ~^  k; end 3'b?1?: begin r3[32:30] <=  g; end default: begin r3 <=  g[c] <=  h ? b ? a :  e ||  k :  ^ w2; r3 <=  7 >=  PN; end endcase end endcase end 3: begin casez (d[7:5]) -1: begin case (e[1:0] + 1) 0: begin r3 <=  w2; end 0: begin r3[31:31] <=  $signed(h[29:27]); r3[c[1:0] +: 1] <=  (a===  d) %  7 <<  6; end endcase end 3'b?0?: begin r3 <= /* x */  (r1 // y + z
  <=  g ~^  (s3[2:2]  ^~  'h734d6a85)) %  /* x */ 4; begin if (a > 
      19 +  h[d[2:0] +: 4]) begin r3[31:30] <=  $signed($unsigned(h[31:31] >>  1)); r3[7] <=  (2'd1 |  c[3:1]) ^~  w2 <  // y + z
  a ? k :  + h[30:20]; end end end 3'b010: begin r3 <=  e; end 3'b0?1: begin case (c) -2: begin r3[31:20] <=  $unsigned((r1 ? k :  w2) <=  f[10:1]); end default ; endcase begin if (5) begin r3 <=  b; r3[15:11] <=  a; end else begin r3 <=  f0(h, {3{5'(3'sh3)}}); end end end default ; endcase case (c) 5'd30, 2: begin case (c[1:0]) default: begin r3 <=  (d ? h :  e)
>>>  6 <  $signed(k); end 1: begin r3 <=  17; r3 <=  r1 ~^  h[24:22] &&  w2[a +: 4]; end endcase end default ; endcase end default: begin begin if (e !=  w2 ? g :  10 <  // y + z
  (w2 ? h :  b)) begin begin if (^ ((w2 ? h	:
       a) <<  // y + z
  3)) begin r3[d[1:0] +: 3] <=  k; end else begin r3 <=  a; r3 <=  w2[11] <<<  6 <=  (d ? r1 :  a) >  e[7:2]; end end end end casez (s3) 3'b11?: begin r3[12:7] <=  (9'sh4c ==  f[10]) -  w2[s3 +: 2]; end default ; endcase end endcase q3 <= r3 ; end
  always @(posedge clk) begin : b4 automatic integer t4_0 = r3; automatic byte t4_1 = $signed($unsigned(s3[2:1] -  k)); automatic int unsigned t4_2 = (e[0:0] ^~  f0(b, d)) /* x */ >  3'd1; begin if (k) begin case (s3) default: begin begin if (~^ (r1 ==  w2)) begin t4_1 =  h ^  /* x */ (r3 <=  5'sh10 ~^  t4_2); end end end 3'd7: begin casex ({a, b}) default: begin t4_0[d[1:0] +: 1] >>>= ({2'(c), 3'('h5d6830d4)} /* x */ ? '1	:  b) <<<  19; end 2'b?0: begin t4_0 =  (t4_1[c[2:0]] ? h :  16'd20394 ^  s3) ? a :  f; end 2'b1?: begin t4_0 |= 16'sh4fa4 /  16 +  (t4_1[7:7] <  f[1:1]) >>>  7; t4_2 += {r1[s3]}; end 2: begin t4_1 =  s3[0:0]; end endcase t4_1 =  {g, 3'(r3)}; end 4'd13, 2: begin t4_1 ^= ~|  (1'd0	<=  a) <<<  r3 +  (h &  32'd2298746743); end endcase t4_1[7:4] =  g[2:2] == 	9'(k >  32'd4064342486); end else begin casez (s3) 3'b1?1: begin t4_2 =  a ~^ w2; t4_1 -= (r1 <  (w2 ? k :  s3)) /  5; end 3'b00?: begin casez (d[7:5]) -2: begin t4_0[28:28] =  a >>  9 <<  5; t4_0 =  (r1[a +: 4] ===  e[7:7]) >>>  e; end 3'd1: begin t4_1 =  ~ k; t4_2 =  9'(c); end default ; endcase end 3'd2: begin begin if (b -  s3[0] !=  (t4_2[28:8] ==  d)
==  (d |  b)) begin t4_2[14] <<<= w2[d[4:0]] +  (! // y + z
  d	<  (a <=  /* x */ c)); end else begin t4_1 ^= g; t4_1 =  ((t4_1 ^~ 
t4_0[26])
      >  a) <<<  6; end end begin t4_2[22:14] =  s3 <<< 
0 ==  f1(w2 ==  k, t4_2[24:24]); end end default: begin t4_1 =
       s3 >>>  2 <<  6; end endcase end end t4_1[d[1:0] +: 1] =  $unsigned(d[3:0]) ==  5'sh11; q4 <= w2 +  (d  ^  r1[0]) &&  h ~^  d ; end
endmodule
