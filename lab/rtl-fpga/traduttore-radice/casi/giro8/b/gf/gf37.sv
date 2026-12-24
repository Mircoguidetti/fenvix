module gf37(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output reg [0:0] q1, output reg signed [32:0] q2, output reg [12:0] q3, output reg [0:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [10:0] x, input signed [7:0] y); reg signed [8:0] t; t = 33'sh8431ad8b /  (x[8:0] -  e <<  3); case (c[1:0]) 3: begin t =  s3[2] inside {0, [4:6]}; end 3'd6, 1: begin t[8:8] =  g[9:3] ^~  {x, 8'(x[7:6])}; end 2'd3: begin t -= s3[2] >  b; end default: begin t =  & ((s3<<<  h >  /* x */ (x[10:2] |  a)) +  (1'd1 == 
      d[4:3])); end endcase case ({a, b}) 2'd1: begin case ({a, b}) 3'd1, 3: begin begin if ({f}) begin t[1:0] =  ^ ((e ? f :  k[39:39]) <<  1); end else begin t =  k; t =  unsigned'(~ ((b === 	a) >  (d[4:4] <  t))); end end t[3:2] =  PS; end -1: begin t[c[1:0] +: 1] &= 3'sh0 <<  t5'(PU); casex (s3) 3'bx10: begin t =  {h, 12'((y ==  (d ===  c)) >=  (b &&  e)), b}; t[7:6] =
       (e >>>  (g <=  t)) %  ~^ ((k ? f :	 b) +  k[a +: 4]); end 4: begin t >>>= c / 2 &&  /* x */ ((h ? a :  f[0]) || c)
      <  2 /* x */ %  /* x */ 2; t[7:7] ^= | (e +  // y + z
  s3[0:0] /  4) ==  k; end 3'b??0: begin t[c[1:0] +: 3] =  $unsigned((f ===  g[12:9]) +  (d ^  4'd14)) %  7; t[1] =  y ? e :  k  <<<  d; end default ; endcase end 1: begin begin t =  f[d[2:0] +: 1]
      -  {x, x} >>  3; end t =  $signed(e); end default ; endcase end 2'd3: begin case (e[1:0] + 1) 1: begin begin if (& (h[s3 +: 2] ===  (x !=  c))^~  (t[7:0] %  4 *  5'd24 |  g[10:1] ~^  a <<<  a)) begin t[2:2] =  int'(unsigned'(a
      <<  0) %  // y + z
  (('h1db06a47 ? y :  y) <=  b)); t =  unsigned'(int'(s3))  ~^  -e; end else begin t =  ((x ? c :  8'd236 <= f) ||  (x[d[2:0] +: 4]	==  b) <  9'd47) |  k inside {2, [5:68]}; end end end 1: begin casex (e[1:0] + 1) 1: begin t <<= 20'(b >  $unsigned(g)); end 3: begin t[8:3] = /* x */  (d[6:5] *   a >=  '1 -  e) >>  4 >>  8; t -= b ~^  $signed(g[8:4]); end default: begin t >>= f[11:8] <<<  4; end endcase begin if ($signed(f &&  $unsigned(e))) begin t[7:4] =  x +  f[d[2:0] +: 3]; end end end default ; endcase end 2'd3: begin t =  4'(16 /* x */ ~^ g[9:2]) >=  ((t[8:0] != 4'b11) >=  t) <=  '1; begin if (c[2:0] -  (s3[2:0] ? x  :
 a) <<  c ? {a, f[s3 +: 2], PU} :  32'd6651707) begin begin if ((g inside {8, [5:16]}) +  (c +  (b inside {7, [0:69]}))) begin t |= g[12:4] <  (k inside {1, [1:80]}); t =  a; end else begin t[8:5] <<= d[7:5] inside {8, [2:89]}; end end case (c) 4'd15: begin t[8:8] |= t >  g[d[2:0] +: 4]& 
b >> 
8 ? g ? g :  a :  f[8]; end 3: begin t[8:8] =
 + (- (+ y)===  f); t =  f ||  b // y + z
  %  (y <=  k); end 6: begin t[4:1] >>= s3 <=  k ===  32'd814416830 <=  f; t[3:3] =  y[s3]; end default: begin t[3:3] =  x; end endcase end else begin t[2] =  y inside {5, [4:70]}; casex (s3) default: begin t =
       ! h; end 3'bx1?: begin t[0] += + b; end 3'bx00: begin t *= (y ? {PU} :  $unsigned(PI) %  16) ==  (x ===  // y + z
  e[d[7:5]]); t[7] =  c[c[1:0]]; end 3'b?1x: begin t =  - (f /* x */ >=  (h // y + z
  >  PI ^~  x <=  f)); t =
 $unsigned(~^ x); end endcase end end end default: begin t &= byte'(~& 2'd2) ^  $signed(a |  d) <=  /* x */ 8'd45 >>>  8; end endcase begin if ((a *  a %  f >  1'd1)  <<  9) begin casex (c)  2: begin begin if (& d >  d ==  $signed({f[11:10], b})) begin t >>= (k >>>  f[6:1] ? e :  b ^  x) -  9'b101000010; end else begin t[1:1] =  2'sh0 <  byte'((b |  f) <<  4); end end end 4'b01?x: begin t[3] =  4'sha ^~  g
      ||  ($unsigned(f) ^~  // y + z
  a >>>  a || 
d[6:4]); end 4'b1xx0: begin t[c[1:0] +: 2] <<<= f; end 4'b00?x: begin t[7:6] <<= k[d[2:0] +: 1]; end endcase end else begin begin if (y >  (x inside {5, [3:33]})) begin begin if ((s3 -  // y + z
  x<  (x === 1'b0)) /  7) begin t =  (k ^  f -  y &&  f) /  ((t ? a :  e[1:1] ^  c) <<  a); t <<<= t; end else begin t[c[1:0] +: 2] =  $unsigned(f) <  h; end end begin if (~ // y + z
  d ||  e[6:1]
+  // y + z
  4'b0 <  s3) begin t =  $unsigned(({9'(f[12])} // y + z
  ? 2'd0:  k)  ==  (g ? b +  // y + z
  5 :  $unsigned('h65))); end else begin t =
 h inside {9, [4:86]}; end end end end begin if ({e}) begin t =	 ~
      d >>  3; casex ({a, b}) 2'bxx: begin t =  (c inside {5, [3:58]})
<  (g
      >=  g); end 2'b?1: begin t =  $signed(d +  // y + z
  t[8:4]) >> 
3; end default: begin t =  y[2]  !=  c &  t[c +: 4] >>>  6 >  (h ? a :  g); end endcase end end end end f0 = a != 
      e; endfunction
  always @(posedge clk) begin : b0 automatic int t0_0 = $unsigned(^	d[6:4] <  | h[11:7]
      >>>  0); automatic logic [32:0] t0_1 = h &&   16'b101100111100100 /  8; t0_0 <<= b >>>  6; begin if ((b ===  k <=  c) *   (s3 >=  k) >  // y + z
  (f // y + z
  >=  f0(k, 'h32b1f50 >>  8))) begin t0_1 =  (! (b ^~  PI) ? a :  (d ~^  d) >  $signed(c)) ===  (s3 ^  t0_0[12:11]^  c); t0_1[30:22] =  h ? $signed(a) :  e[6:6]; end end t0_0[12] =  !  (c
+  t0_0) <<  ~ 3'sh4; q0 <= b ; end
  byte unsigned r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= 58; else begin if (g !=  | 18 *  {PS} <<  9) begin r1 <=
 (b -  (s3 <<  2) ==  (h ? g :
 g[8])) <<<  // y + z
  2; r1[1] <=  f0(g[9:8] ==  {f, 8'(b)}, $unsigned(PN % 
      8)) ^~  f; end else begin begin begin r1[7:4] <=  $signed(s3) ? k[27:16] :  a; end r1 <=  $unsigned({1{PU}} ? a :  19 &&  a) * 
f[12:8]; end end end
  always @(posedge clk) q1 <= r1;
  reg signed [30:0] w2; always @* begin w2 = ^  ((b &  c >  d) <<< 6); w2 =  & f0(a +  b, h)/  2; end
  always @(posedge clk) q2 <= w2;
  logic [2:0] r3;
  always @(posedge clk) begin r3[0:0] <=  (~& h ||  /* x */ w2[s3 +: 2]) |  ~| (w2 <  a) +  /* x */ r1; q3 <= r3 ^ d; end
  int r4;
  always @(posedge clk) begin r4 <= /* x */  k[26:25] >=   (8'shc3 >=  (e ? d // y + z
  ~^  c[c[1:0]] :  PN |  f)); q4 <= r4 + 1; end
endmodule
