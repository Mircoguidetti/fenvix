module gf120_c0 #(parameter N = 2, parameter signed [5:0] K = 5) (input clk, input [32:0] x, input signed [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf120(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [23:0] q0, output reg [7:0] q1, output reg signed [31:0] q2, output reg [7:0] q3, output reg signed [12:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input signed [10:0] x, input [7:0] y); reg signed [8:0] t; t = b !=  (e <<<  7 ||  // y + z
  (16'b101000110010111 ? f // y + z
  :  x)); begin if (c <=  | c ===  + ('0 ~^  8)) begin begin if (g >>>  (9 >>  6)) begin t -= e; t[c[1:0] +: 3] >>= c ^  ~^ c; end else begin t[8:3] =  k &&  s3 >=  s3; t[4:4] =  y <  e; end end end end t >>= t !=  s3 -  (c >>  6); if (| c >= 
      x ~^  $unsigned(h) >  t[c +: 3]) return d ? (c <<<  7) *  (12 >=  e) :  8'sh95; return t; endfunction
  function automatic signed [7:0] f1(input signed [7:0] x, input [7:0] y); reg [4:0] t; t = s3[0] %  5; casez ({a, b}) 2'd1: begin begin t =  1'd0; begin if (20'(a) >>>  1) begin t =  f <=  PI ||  t; end else begin t =  - (f >>>  5 << 
1); end end t =  ('1 ? 3'sh1 :  11) >   (e ===  c) ^~  y; end t >>>= | 33'd26817042; end 2'b10: begin begin if (d) begin t[4:4] =  ^ (f // y + z
  ? s3 // y + z
  :	 t) !=  d[3]; end else begin case ({a, b}) default ; -1: begin t <<<= b >  f[8:2]; end 2'd0: begin t =  {1{4'(2'b0)}}; t[3] =  g +  (t +  /* x */ (a !=  1'd1)); end 2'd0: begin t[4:4] <<<= ~& t >  {x[s3], y}; end endcase end end end default: begin casez (e[1:0] + 1) 1: begin t[3] <<= y *  {PU, s3}; t += b; end 2: begin casex (e[1:0] + 1) 2: begin t <<<= 8'sh81 ~^  (x
      ? 16'd34771 :  g[4:0]) >=  t; end endcase t =  s3[2:2]; end default: begin t >>>= & (f ? s3 ^  14 :  x); end endcase t =  | /* x */ (PI *  '0 >  // y + z
  x); end endcase case (c) 5'd1, 0: begin t -= k ? 8'sh9 <  t :  e; end 6: begin t[3:2] =  (k <  h ^~  c[3:3]) ==  (4'b1011 ===  d) +  (t <=  s3); t =  h[18:0]; end 4'd6: begin casex ({a, b}) 2'bx1: begin t =  f[0]; begin if (g) begin t =  h >=  ('1 ==  a); t =  ~&
b; end else begin t ^= b %  7 /  3; end end end 2'b01: begin case (e[1:0] + 1) 4: begin t =  h ===  x; t = e >  (3 ^~  /* x */ f); end 0: begin t[4:4] =  s3 >=  s3[2:2]; end 4: begin t[0] =  (x[d[7:5]]	+  y ? k :  7 + 
c) -  (k  <  c); t =  f[11:11] *  a ^  f !=  /* x */ g &  g[d[2:0] +: 4]; end default ; endcase end 2'd2: begin casex (s3) default: begin t[4:4] -= s3 >>>  6; end 4: begin t =  (s3 >  c |  f) >>>  2; end 3'b0x?: begin t ^= t[4:1]; t =  b <<<  4 ? '0 ? 32'sh58d3826b :  x ===  h
      :   h; end 2: begin t =  g *  (- d %  3'sd2); end 3'b0x?: begin t[2:2] =   $signed(8); end endcase t =  $signed(d) ^~  -  (y[7:7] |  f); end endcase t =
       ~ x[2]; end 4'd1: begin t =  ! h[5]; end default: begin case (d[7:5]) default: begin t =  (k !=  x) <<<  5; end -2: begin begin if ((c >>>  2) *  d[6:5] >=  ~ (g[c] ? h[d[2:0] +: 4] :  s3)) begin t >>= a >>  6; end else begin t[0:0] =   (y ? x[s3] ==  k[12] :  y) >>  5; t ^= h||  c; end end end endcase end endcase if ({b}) return d &  y; return t; endfunction
  wire [3:0] z0; wire [19:0] v0; assign q0 = {z0, v0};
  gf120_c0 #(.N(9), .K(-1)) u0 (.clk(clk), .x(f1(a, s3) ||  (a ^  d) *  f[8]), .y(e[d[2:0] +: 3] ? d
<<  3 :  PU & 
b), .v(v0), .z(z0));
  byte w1; always @(*) begin w1 = a; begin if ($unsigned(d) >> 	d[6:4]) begin begin begin w1 =  d[s3] ? t5'(a) :  | e[s3]; w1 =  f0(e, 33'd326626151) >  4'b111 <<  8; end w1[4] &= ~ (f0(g[c], 'h50d821ef) ^~  1); end begin begin if (({4'(k), 7'(b), PU} ^~  32'd2606958744) >  f) begin w1[d[1:0] +: 1] += d[a +: 2]
&&  & e; end else begin w1 >>>= f0(w1	||  'h97, a
      +  0) ~^ 
      e; end end w1 =  ~ /* x */ e[5:4]; w1[6] |= PN ? g != 
      g ||  0 :  a; end end end begin if (! {b, k}) begin begin if (s3 /  3'sd2) begin w1[1] =  ~| a ? c[c[1:0]] <<  3 :  (a ^~  w1) >>  32'shfd818cf7; end end casex ({a, b}) 2'bx?: begin begin if (b ? 11 :  d) begin w1[5:5] -= {e, 10'(~& d >>> 
      7), w1}; w1[4:4] =  $signed('h7) ~^  k[28:5] ^  t5'(a); end end end endcase end else begin case (d[7:5]) default ; 4: begin casex (e[1:0] + 1) 2: begin w1[5:4] =  (k -  e ? h ~^  c :  d[7:6]) ? f[a +: 3]	:  k; w1[7:7] =  g >  d <=  s3 ^  w1; end 0: begin w1 =  k ==  {e[0]} <<<  1; w1 =
 {11'(h +  (w1 <= 	s3)), PU, g}; end default ; endcase end 3'd7: begin case (e[1:0] + 1) default: begin w1[d[1:0] +: 4] += 4'sh2; end 4: begin w1[c[1:0] +: 4] *= (d >   k) *  1'sh0; end 1: begin w1 =  d; end endcase casex (c) -3: begin w1 =  e -  ((w1 ? b :  c)-  g[15:14]); w1 *= $signed(g *  (s3 == 	b)); end 4'd5: begin w1 =  ~^ 32'shdef68280; end 5'd13, 3: begin w1 =  ~& h; end 4'bx?xx: begin w1 += {e, s3}; end endcase end endcase w1 =
 ~^ (c +  a ^~  w1[4:4]); end end end
  always @(posedge clk) q1 <= w1;
  logic signed [2:0] r2 = 1;
  always @(posedge clk) begin begin if (f0(g[11:6], $unsigned(33'shbd19ec7b) ===  c)) begin case (s3) 3'd2: begin begin if (s3[1:0] ~^  (a ||  (f /* x */ ? s3[1] :  s3))) begin r2[2:2] <=  w1; end end begin if (a) begin r2 <=  (h <  a) >>  7 <=  ('h48 >=  c[3]); end end end -3: begin begin if ((c ? c[3] :   e) +  d ===  // y + z
  (~ PI
!=  b)) begin r2 <=  16'b1101101101101111; end else begin r2[0] <=  (f1(f, g) >=  1'sh0) *  (b +  d !=  w1); r2 <=  f; end end r2[0:0] <=  9'(a >>>  c ^  (c ^  s3)); end default: begin r2 <=  + 16'sh330; r2[0:0] <=  c >>>  0; end endcase r2[0] <=  t5'(k /* x */ ===  c) /  16; end end q2 <= r2 ; end
  bit signed [9:0] r3; always @(posedge clk or negedge rst_n) if (~rst_n) r3 <= 3; else begin case (c) 1: begin begin r3 <=  w1[5:5]; r3 <=
 2'sh2 ==  (s3 ^  w1); r3 <=  g >>  8 ==  unsigned'({10'(b)}); end casez (d[7:5]) 3'b??0: begin r3[3] <= /* x */  s3 ? PU :  k |  {f[c +: 2], b, PS}; end endcase end 5'd3, 0: begin r3[5] <=  + d; r3[9:8] <=  d ? 3'sh4 /* x */ -  h
:  int'(b) // y + z
  |  {PU, 9'(e)}; end default: begin r3[7] <=  b ? f <  e[a +: 1] << 
      5 :  a; r3 <=  a ? g[d[3:0]] /* x */ :  f -  c; end endcase end
  always @(posedge clk) q3 <= r3;
  logic [2:0] w4; always @(*) begin w4 = (w1 >=  h[26:11] ? k[25:2] : /* x */  w1[3:2]
      *  // y + z
  d) /* x */ ? f1(4 >=  h, a) :  c; casex (d[7:5]) 4'd13, 3: begin w4 ^= f &  g; w4 =  w1; end default ; endcase end
  always @(posedge clk) q4 <= w4;
endmodule
