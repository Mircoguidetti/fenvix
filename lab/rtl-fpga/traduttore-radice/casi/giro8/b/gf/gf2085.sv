module gf2085(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [3:0] q0, output reg [12:0] q1, output reg [63:0] q2, output reg signed [31:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic t5 t0_0 = $signed(2'd0 ? 1 :  h) <<  5; automatic logic [32:0] t0_1 = 8 >=  PS; automatic logic signed [30:0] t0_2 = h ? e >=  c[3:3] <<<  3 // y + z
  :  6 ^~  d[a +: 1] ^~  // y + z
  (f[8:0]
||  g[15:11]); t0_0[0] =  h[18] <<  1 <<  0; casez (e[1:0] + 1) 2: begin begin if (b) begin t0_1[16:15] <<= e; end else begin t0_0 =  b; end end end 0: begin t0_1 =  {e, f[c +: 1], 1'(b)}
>>  3; end 1: begin casex ({a, b}) -1: begin begin if ((d[7:7]
^~  s3) & h +   a) begin t0_2 =
       {3{t0_2}} !=  (k[a +: 1] ==  a) ^~  (s3 *  h /* x */ |  c); t0_2 |= ((t0_1 ? s3 :  k) ? f[11:9] ~^  t0_2 :  c) >>  6; end else begin t0_2[11:5] >>>= 16'd12320 <  (k	<  {PS}); end end t0_0[4:2] =  + ('1 ^  k[17:2]) &  t0_1; end 2'b1x: begin begin if ({f}) begin t0_0 &= ~& ((d ? t0_1[30] : g)
      &&  c >  t0_2); t0_2 = /* x */  (3'd6	? s3 >>  5 :  g) |  f; end end end default ; endcase end default: begin casex (c[1:0])  5: begin begin if (g ||  (f &  a) <<<  ('hd565fad ~^  a)) begin t0_2 >>= ~^ f <<<  4; end else begin t0_1 =   c; end end end 2'b11: begin begin if ($signed(k[21:6] ||  8)) begin t0_2 =  e % 
8 ===  f; t0_0[1:1] =  $signed(8'shfd) +  (a <<  b) >  (e <<<  0 ? c :  s3); end else begin t0_0 =
 d *  t0_0; t0_1[29:22] =  b	>>  2; end end t0_2[29:21] >>>= a >>>  7; end 2'd2: begin t0_1[d[1:0] +: 2] =  ((t0_2 |  f)>>  PN)
* 
      t0_1[16:2]; begin t0_1 =  ~| (g[c] <<<  e[s3]); t0_1 =  s3; t0_1[27:26] =  ~ t0_0; end end 2'b?1: begin begin t0_1[28:21] <<= t0_2[22:7] >>  4 ~^  (s3 ? a ? PU :  f[9:5] :  t0_2); t0_0 =  s3 >=  (e ^~  32'sh4664c337) ^~  'h1 *  d[2]; t0_2 =  signed'(a); end t0_1[24:18] =	 k; end endcase end endcase begin if (| c ? d >  (h &  'h0) :  $signed(0) // y + z
  ? ~& 16 :  e <  e[6:5]) begin t0_0[0:0] =  (g	|  s3)^~  h[31:31] *  c; t0_2[d[1:0] +: 2] |= ((d // y + z
  ^~  t0_0) >  t0_0[4:4]) >>>  3; end end q0 <= t0_0 ~^  &  a <=  k ; end
  always @(posedge clk) begin : b1 automatic logic signed [69:0] t1_0 = {PS, PS} ? $signed(f) :  (e[5:1] ^~  c[1]) / 
      3; case ({a, b}) -2: begin t1_0 =  d[7:4] &  k +  (f[10:6] >  k); end -3: begin t1_0 =  a <<  7; t1_0[35:26] =  ! (e	||  d); end default: begin t1_0 <<<= $unsigned(g[14:14] >  e[4:4]); end endcase t1_0[48:44] ^= ^ (~^ a); q1 <= PS ; end
  logic [47:0] r2;
  always @(posedge clk) begin r2[29] <=  c; q2 <= r2 + 1; end
  bit signed [9:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 88; else begin case ({a, b}) 4: begin casez (e[1:0] + 1) default ; 3: begin r3 <=  s3; end 0: begin r3 <=  r2[17] |  ((b ? f : e) ? h
? g :  '1 :  b); end 2: begin r3[6:2] <= // y + z
   d[6:5] >>>  9 /* x */ !=  (h ~^  (s3 /* x */ &&  8'sh9e)); r3[5] <=  (d ==  7) <<< 
      (h +  h &&  r2); end 2: begin r3 <=  h  ^~  $unsigned($signed(f[1:1])); end endcase end -2: begin begin if (signed'(b +  e)  ? c :  'h2c <<<  a ^~  k) begin r3 <=  ('h6 ? 12 :  g) * 
      g; r3 <=  g ^  (r2 ||  '0) >  (9 || 	r2); end else begin r3 <=  {s3[2:2]}; r3 <=  $unsigned(r2[28:25]); end end begin if (c ||  $unsigned(18)) begin r3[8] <=  $signed(k); end end end 3'd7, 0: begin r3 <=  (a /* x */ ? e[6] :  a	|  f) ==  {PU, PS} >>  3; case (c) 4'd7: begin r3 <=
 - (k[37:26] >>  7); end 5: begin r3 <=  & 1'd1; end default ; endcase end 2'd0: begin begin r3[8:7] <=  e // y + z
  ||  (s3[2:2] ||  c) <= 
e; end r3[5:4] <=  e[c[2:0]] // y + z
  ===  (s3 ^  c) /* x */ ^  c; end default ; endcase case (d[7:5])  4: begin begin if (int'(~| g) ==  (s3 ^~  k[39:4]) +  r2) begin r3 <=  s3; r3 <=  (e ~^  s3 ||  f) /* x */ %  1; end end end -1: begin r3[0:0] <=  {r2}; r3 <=  g; end endcase r3 <=  - g[d[3:0]]; end
  always @(posedge clk) q3 <= r3;
endmodule
