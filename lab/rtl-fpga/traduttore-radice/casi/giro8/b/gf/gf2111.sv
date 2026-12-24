module gf2111_c3 #(parameter N = 5, parameter signed [5:0] K = -17) (input clk, input [8:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = ~y;
endmodule
module gf2111(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output [63:0] q1, output reg [0:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input [2:0] y); reg [15:0] t; t = h[3]; begin if ({10'((4'b0	!=  a) <=  (c	<=  a)), d[4]}) begin begin if (^ (e[7:4] ? s3[2] : /* x */  d)) begin begin if (~^ (x[3:2] <= 
      a
%  5'd9)) begin t ^= (c ? e :  t) ==  y
      ^  19; t <<= h; end else begin t[1:0] =  e[d[7:5]] ^~  g <  9 ^~  (d[d[7:5]]
? e[1] !=  h[22:13]	:
       ~ 'h4); end end begin if (t[d[3:0]] &  k) begin t =  {h}; t[14:7] -= {3{s3}}; end else begin t -= byte'(4'd2) <<<  0; end end end else begin t[15:13] =  e[s3 +: 3] +  b; t[7] >>= ^
      g /  1 +  ({1{c[3:0]}} ||  // y + z
  y); end end end else begin t[15:15] =  h <  d !=  s3 ===  c; end end if ((t[s3 +: 3] ? b : // y + z
   c) *  (s3 -  h) <=  d) return h; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [15:0] t0_0 = (a /* x */ ? a <<  c :  unsigned'(g)) ==  1 %  4 >>  4; automatic logic [2:0] t0_1 = & ('h62 !=  h); begin begin if (f0(t0_0, d) &&  {5'(e[4:3]), t0_0, 4'(t0_0[9:7] ? d :  k)}) begin t0_1[2:2] =  c ~^  t0_1 >>> 4; end end end begin if (~| f0(e, t0_0[12:5] >>  0)) begin t0_1 =  t0_1; end end begin if (e[4:4] *  k ==  k < 
9'b111111000 >=  // y + z
  20'(c)) begin begin t0_1 =  b >  s3; end case (c[1:0]) 2'd2: begin begin if (c) begin t0_1 >>= $signed(b); t0_0 =  c ? ~ h /* x */ :  (5'b10 // y + z
  ||  b) <<<  (s3 !=  h); end else begin t0_0 =  9; end end t0_1 =  + (& 8'b11000110 <  (k[c +: 3] <  b)); end default: begin t0_0 =  (16'd35148 ~^  /* x */ d) /  4'sd5 +  // y + z
  (('h5 ? f[7] :  PN) != 
      h); end endcase end else begin case (s3) -2: begin begin if (s3 /* x */ &&  h[g[4:0]] <=  unsigned'(a)) begin t0_0[12] = (k[30:30] !=  s3[2:1] &&  ! 2'b10) >>>  6; t0_0[d[1:0] +: 1] =  int'(3'b11 == t0_0); end end end 4'd0, 0: begin t0_0[14] <<= - t0_0; end default: begin t0_0[14:14] = /* x */  (b >  (a <  // y + z
  d[7:6])) +  {s3}; t0_0 =  f0(9'd297 -  a, k[d[2:0] +: 3]) % 
      2; end endcase t0_0[11] =  h !=  (8'd20 &&  (e[5:2] ? g :  e)); end end casez (c) default: begin begin t0_0 =  (c <= t0_0) *  + 'h3; t0_0[d[1:0] +: 3] -= 2'd3; case (e[1:0] + 1) 0: begin t0_0 >>>= t0_0 ? s3[2:2] >>  2 :  k; t0_1[0:0] -= - (h[s3 +: 2] ~^  PN); end 1: begin t0_1 <<<= k <<<  (c /* x */ >>  (k[d[2:0] +: 3] ? a :  e)); end 2: begin t0_1 =  f0(d, t0_1) ==  t0_0; t0_0 ^= (s3 ~^ d) +  $signed(e) >>>  ! k; end default ; endcase end t0_0 >>>= (b ? f -  // y + z
  k :  k[3:1])
      &&   ~& a	>=  t0_0; end 4'b1?11: begin begin if (32'shee9c460b) begin t0_0 =  $signed(c) >>  // y + z
  (t0_1[1] +  e <<  6); end else begin case ({a, b}) 2'd0: begin t0_1[0] = // y + z
   c; end 6: begin t0_0 =  a &  t0_0; end -3: begin t0_0 =  b >   s3; t0_1 =  ~ (!
      h[31:24] ===  b); end 2'd2: begin t0_1 =  (t0_1 |  k[a +: 4]) *  19 ? d :  g[d[3:0]]; end default: begin t0_1 =  f0(f ===  c, t0_0[d[2:0] +: 3]) & ! $signed(1); t0_0 =  c[3:3] <=  g; end endcase end end end 4'b00?1: begin case (c) 4'd14: begin t0_0 =  ~| b; end 6: begin begin t0_0[13:13] =  s3[2:2] >>  0 !=  c <<<  7 != b; t0_0 =  $unsigned(k // y + z
  <<   9); end begin if ((f >  d +  c) <<<  t0_0[14:0]) begin t0_1 =  {PU, PU, PU}; end else begin t0_1 =   c[1] <<  // y + z
  5; t0_0 =  20'(k |   7); end end end 1: begin begin t0_1 = // y + z
   $signed(h[c +: 1]) // y + z
  >>>  9 <<<  3; t0_0 =  ('h6 ? e  :  g) >=  k ^~  ~ (b &  f); t0_0[1] =  (h ^  9? $unsigned(d[7:7])	:
 b &  e[7:5]) /  16; end begin if (t5'(4'(t0_0)
      >=  t0_1)) begin t0_0 =  ~^ (3'd1 >>  7); end else begin t0_1 =  (k ^~  19) <<<  4; t0_0 =  ~ t0_1 === 	{t0_1, e[5:1], 7'(19)}; end end end 7: begin t0_1 &= t0_0[5:2] >  $signed(d); end default: begin begin if ({PS, b}) begin t0_1 >>= g; end else begin t0_0 <<<= (d |  a &&  b) &  (d
      ? d :  k); end end begin t0_1 =  t0_1 >>>  5 ~^  ~^ a
      /  5'd9; t0_0 =  + e >>>  (e >>  5); end end endcase t0_1 =  $signed(s3[2:0]); end 4'b?010: begin t0_1 =  b; t0_1 =  $signed(20'(s3 // y + z
  && '1)); end endcase q0 <= d[a +: 4] -  a <  ~^ (d[c[2:0]] *  c) ; end
  wire [19:0] w1 = + (~& b);
  assign q1 = ~| {8'(a), 3'(19 <=  e), 6'(a)};
  reg [3:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else case (d[7:5]) -1: begin r2 <=	 (3 &&  h[13:8] ||  /* x */ k[33:18] ^~  a) <  a; end 3'd5: begin r2 <=  {g, k[37:25]}; begin r2 <=  g+  /* x */ b &  g +  /* x */ f; end end 3'd7: begin case (d[7:5]) 1: begin r2[3] <=  $signed(d[5]) ==  ! c *  | 3'sh3; end 5: begin r2 <=  $unsigned(d // y + z
  >>  d[s3 +: 2]); r2[3] <=  {s3, c[3:2], 3'(h[27:0] ===  a)} <<<  'hf1; end 4'd14, 1: begin begin r2[0] <=  c; r2[2] <=	 h; end r2 <=  $signed(c); end default: begin r2 <=  (f |  d) *  (b >>>  8); end endcase case (c) -3: begin r2 <=  {4{3'(b <<<  19)}}
? '1 ? a :  h : /* x */  ~^ /* x */ d; end -3: begin casex (c) 4'b1xx1: begin r2 <=  e[7:5]	<=  s3; r2[3] <=  w1 -  d <<  8 ? g >  h[g[4:0]] :  g /  4'sd5; end 4'b??00: begin r2 <=  e[5:1] ^~  (e %  5'd9 ? k[c +: 4] : /* x */  12 ? h[30:19] :  w1); end 4'b?x?1: begin r2 <=  20'(a); r2[2:1] <=  f[d[2:0] +: 2] // y + z
  >>  0; end 4'bx?x0: begin r2[2:2] <=
       w1 ^  $signed(e[s3])
      <  (a ||   d); r2 <=  {h, w1}
!= 
      33'b100110110011001100110000111100001; end default: begin r2 <=	 k[4] <  a +  a // y + z
  ~^  s3[2:0]; r2 <=  (| h? s3 :  c) <<<  7; end endcase r2 <=
 k; end default: begin begin if (d) begin r2 <=  k; r2 <=  a; end else begin r2 <=  k; end end case (d[7:5]) default: begin r2 <=  & ((8'd226
      > 
      f[s3 +: 2]) +  b); end 4'd0, 3: begin r2[3:3] <=
       ~& (b ? w1 :  g); r2 <=   ($unsigned(e) /* x */ ? w1[18:2] :  b) ^~  4'(k); end -1: begin r2[3:2] <=  (int'(c) ? s3 :  c +  c) /  8; end 6: begin r2 <=  h |  {d[d[2:0] +: 2]} ? e[c[2:0]]	:  a; r2 <=  w1[19:11] ~^ ~ (k &&  e[5]); end 3'd0: begin r2 <=  (('0 ? f[12:7] :  e) !=  'h26a1ccdd >  4'sh7) <=  (k[17] |  d); end endcase end endcase end 3'd3: begin casex (s3) 3'b000: begin begin if (k[d[2:0] +: 4] |  $signed(20'(d))) begin r2 <=  s3 *  (h[31:5] |  k <<  c); r2 <=  (d ||  ~|
a)
==  (k ||  w1[c +: 3]); end else begin r2 <=  h[d[4:0]] | 	a ? k	&  d :  g; end end r2 <=  byte'((g[13:11] ^  d) >= 
      (c >=  w1)); end 3'b01x: begin case ({a, b}) 2'd2: begin r2 <=  c; r2 <=
       $signed(e[2:2]<<<  7); end 2'd2: begin r2 <=  e[c[2:0]] >> 	4; end 7: begin r2 <=  (a ? h[26] :  s3) |  (b ? b :  a) ? k :  f; end -1: begin r2 <=
 'h4cd75a3 ^~  f0(k || w1, b); r2 <=
 a
      !=  20 -  9'(f); end default: begin r2 <=  19 // y + z
  +  k[a +: 4]; end endcase r2[3:3] <=  g[c +: 4] >>>  a -  | c[3:3]; end 4'd1, 0: begin begin if (({6'(c), PU} ? h :  d) <=  k[21]) begin r2 <=  s3 ||  c <<<  9; end end end 3'b00?: begin casex (s3) 3'b?00: begin r2[3:3] <=  ({h[g[4:0]]} ===  (h !=  k[c +: 3])) <  (s3 |  w1 ? s3 !=  e :  g[a +: 4]); r2 <=  e; end 3'b??1: begin r2 <=  {3{e}} ^  e; end 3'b0?1: begin r2 <=  e[7:7] <  (e &  s3) ? c :  (w1 ~^  PI) === 	k *  b; end default: begin r2 <=  b // y + z
  +  d; r2 <=  byte'(c !=  a); end endcase r2 <=  (w1 // y + z
  !=  e %  16)
      <=  (~&
s3 && 
w1); end default ; endcase r2[3:3] <=  (a || w1 /* x */ === 
e) |  (s3 ? 32'd1664874325 :  h /* x */ |  e); end default: begin r2 <=  {w1, w1, 9'(b)} ? h :  h // y + z
  ||  /* x */ g[s3 +: 4]; end endcase
  always @(posedge clk) q2 <= r2;
  wire [3:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf2111_c3 #(.N(10), .K(-3)) u3 (.clk(clk), .x(b %  // y + z
  3'sd2), .y(h), .v(v3), .z(z3));
endmodule
