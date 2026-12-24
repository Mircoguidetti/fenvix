module gf1115(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg signed [12:0] q1, output reg [32:0] q2, output reg [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [3:0] x, input signed [2:0] y); reg signed [15:0] t; t = 4'shf /* x */ *  (a +  e[5:4]); begin if (t[c +: 4] ~^  (16'sh5506 ^  k)) begin case (s3) 4'd6, 0: begin t &= t; end 4'd5, 1: begin t =  a >>  0; end 3'd5: begin t[14:4] =  e; begin t >>>= $unsigned(e); t[6] =  t[c] >>  9; t =
 {8'(4), y} // y + z
  ? a  :  f[a +: 4] *  b >  f; end end -3: begin t =  g[d[2:0] +: 3] >=  (t >>  5	>  s3); casex ({a, b}) 2'bx0: begin t =  f[8:6] / 	16 <=  t ==  1'd1 >>>  1; t[d[1:0] +: 3] *= (s3 &  g) %  3'sd2; end 2'bx0: begin t >>>= ((d /* x */ ? y :  a) ~^  PS) +  /* x */ x; end -2: begin t =  ~^ k ||  4'b0; t[13] =  ~ ($signed(h) >>  2); end endcase end default: begin t =  x %  5; end endcase end end t[13:1] *= d <  a; case ({a, b}) default: begin t[11] =  d ^  PI; end 2'd1: begin case ({a, b}) 2'd2: begin t =  (e[2:2] ? c :  15 ? 16'd62268 : /* x */  f) %  2; casex (c) 4'b010?: begin t ^= c ^  (12 ~^   s3); end 4'd7: begin t =  (b ? f :  b) <<  8 <<<  1; end default: begin t[15:14] <<= f; end endcase end 0: begin begin t =  x[3:2] *  t; t =  ((k ? h[c +: 3] :  a) ||  b >>>   y) %  5; t ^= f; end t =  (h !=  0) > 	t[13:11]; end 3'd3, 3: begin case ({a, b}) 2'd0: begin t[9:5] >>= + 2; end default ; endcase case (s3) 4'd6, 1: begin t =  f[d[2:0] +: 3] ===  h &  (x[3:3] // y + z
  ^~  3'sh5 ^  a); t[7:5] <<<= f
      >>>  1 &&  ((d ||  h) &&  e); end 3'd6: begin t[13:5] =  {x}; end endcase end 3'd3, 1: begin t[13:10] =  s3; begin if ($signed(- // y + z
  k[s3 +: 3])) begin t[15:10] = int'(13 %  1 ? 33'd3956721641
      :  ! s3); t[9] =  (b ? h :  d	~^  // y + z
  f) <= 
$signed({PU, 7'(h), a}); end end end default: begin t =  h; end endcase end endcase f0 = ~| (e[4:4] ===  19); endfunction
  function automatic signed [7:0] f1(input [10:0] x, input signed [2:0] y); reg signed [8:0] t; t = ~& x; t =  + (f === 
      t ? ~ 16'd57694 : /* x */  f); f1 = ~| b; endfunction
  always @(posedge clk) begin : b0 automatic logic [69:0] t0_0 = h[d[2:0] +: 4]; begin t0_0[d[1:0] +: 2] =	 h; end begin if ({g, g, 2'(t0_0)}) begin t0_0 &= {g}; end end q0 <= 20'(c[1] -  g[s3 +: 2] ===  3'sh6) ; end
  logic signed [11:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 40; else begin if (^ h ? d :  | e[7:7]) begin begin if (c[3] ? ~ 33'sha463ffdd :  16'd38290%  5) begin case (c[1:0]) -3: begin r1 <=  k <<  0
==  k ||  $signed(e[1:1]  ==  c[3:3]); r1[9:8] <=  f1(f[9:6] %  2, f ? e :  1'sh1) +  k; end -2: begin r1 <=
       (s3 + 
c) *  ~& h[13:5] ~^  (g ? 4'sh7 :  1'b1) *  13; end default ; endcase end else begin r1[11:6] <=  h ~^  k; r1 <=  ((k[23] ? b
:  g) &  ~^  b) <=  {6'(| a), k, PS}; end end end end
  always @(posedge clk) q1 <= r1;
  logic [31:0] r2;
  always @(posedge clk) begin begin if (s3 -  $signed(k >=  s3[1:0])) begin begin if (^ ((d /* x */ ==  17) %  1)) begin r2 <=  5'sh7; begin if (c) begin r2 <=  $signed(c
      /  7); r2 <=  (a ||  /* x */ (e ? f[12:7] :  d[5:5])) ^~  20'(g); end else begin r2 <=  (5 |  d) ^~  b ^  f >>  1'sh0; end end end else begin casex (d[7:5]) 3'b??x: begin r2[25:23] <=  k <<<  0 ? s3 >>  // y + z
  5 /* x */ ? a ? h :  12 :  f <<  /* x */ 5 :  c; end 5: begin r2[15:10] <=  {8'(r1[6:4]), PU, PS} >>  (f[11:11] // y + z
  &  g); r2[d[1:0] +: 2] <=  ^ s3[2:2] << 6; end default: begin r2 <=  f[c +: 2] === r1[10:9] <  (15 ===  e); end endcase end end casex (d[7:5]) 0: begin casex (e[1:0] + 1) 4: begin r2 <=  {k}  !=  ($unsigned(c[c[1:0]]) ? h // y + z
  :  s3 |  a); r2 <=
       a <=  ~^ f; end 3: begin r2[23] <=  k[23]; end 1: begin r2 <=  a <=  ({5'(e), h[29:11], d}	? g :  f[s3 +: 4] ~^  8'sh43); end 3: begin r2 <=  e[a +: 1]; end default: begin r2 <=
       ! f[d[2:0] +: 1]; r2 <=  byte'($signed(4)); end endcase r2 <=  a; end 3'd6: begin r2 <=  9'sh155; end 3'b00x: begin begin if (k[38:37]) begin r2 <=  32'd294508783; end end begin r2[21:21] <=  r1; r2 <=  b ^~  ('hd4 ===  d ^~ f0(k, s3)); end end 3'b1x0: begin r2[29:28] <=  r1	||  ((k ? s3 :  f) ? a :	 byte'(d)); case ({a, b}) -3: begin r2 <=  ~ f >=  $signed('h9f5603c); end default: begin r2[19:8] <=  k[39:39]; r2[30:29] <=  {PU} ? b <<   b :  s3[1:1]; end endcase end default: begin r2 <=  f1(s3, k[16] |  e); end endcase end else begin begin if (f[10:6] ==  $signed(a)) begin r2[29:26] <=  - /* x */ e >>>  8; begin if (9'd365) begin r2[d[1:0] +: 3] <=  d &&  (a	===  a)
-   g[8]; r2[c[1:0] +: 1] <=  unsigned'($signed(s3)) ^  g ===  e; end else begin r2 <=  (s3 &&  h) ^   18 ^  e <<<  h; end end end end r2[19] <=  (s3 >  g <<<  a) %  5; end end q2 <= r2 + 1; end
  always @(negedge clk) q3 <= a >  s3;
endmodule
