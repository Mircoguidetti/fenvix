module gf19_c2 #(parameter N = 4, parameter signed [5:0] K = -9) (input clk, input signed [7:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf19_c3 #(parameter N = 3, parameter signed [5:0] K = -18) (input clk, input [32:0] x, input [19:0] y, output reg [7:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y >>> 1;
endmodule
module gf19(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg [0:0] q1, output [23:0] q2, output [27:0] q3, output reg [7:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [7:0] f0(input [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = s3 ? e || 	{b} :  (x |  t[3]) >  (a inside {5, [2:33]}); begin if ((e[d[7:5]] ||  ! a) ~^  f // y + z
  ===  a) begin begin if (- c &  (x[3]
^~  & 32'b11000011100101001010011110010110)) begin begin t >>>= PI; t += {2{d}}; end casex ({a, b}) 2'b01: begin t =  ((x  !=  /* x */ g <=  d) <<  1) *  (~&
x +  $unsigned('hc0)); t[2] >>= d; end default: begin t += $signed(PS) ==  e ? & s3 ? k[28] :  ~^ (c <  b) :  d; t =
 c; end endcase end else begin t =  b; end end end else begin t += d  ~^  /* x */ (e ? d :  d !=  k inside {1, [3:15]}); end end begin t[4:3] =  $signed(x) <  ^ y[7:7]; end if (e[7:7] >>  3) return s3  &  19; return t; endfunction
  always @(posedge clk) begin : b0 automatic logic signed [30:0] t0_0 = a	>> 
6; automatic logic [2:0] t0_1 = - {PU}; begin if (b >>>  4) begin t0_0[27:23] =  e[7:3] & 
      (~ k[c +: 1] ^  // y + z
  & (h >=  k[18:17])); t0_0[29:8] =  s3
>  8'shc3 &  /* x */ b >=  /* x */ d[d[7:5]] <<<  5 <  16'd20393; end else begin t0_1 =  $signed(signed'(a)) |  $signed(t0_1 <<  0); case (e[1:0] + 1) default: begin begin if (e) begin t0_1[0] =  (b inside {8, [0:54]}) >>>  d[s3 +: 2]; end else begin t0_1 =  (h <<  6) +  f |  (t0_1 |  f0(3'd1, 1 -  // y + z
  f[d[2:0] +: 3])); t0_0 =  b <<  5 ~^  h; end end end 3: begin t0_1[2:2] =  $signed(~^ g <=  t5'(s3[1:1])); end 4: begin begin t0_1[2:2] *= $signed((f[12:11] >  d)	>>>  1); {t0_0, t0_1} =  h; end begin if (&
      (t0_0 ^~  t0_0[c +: 2]) ^  ~| ({t0_1, PS} ? t0_1 :  32'd1242165890)) begin t0_0[5] += t0_0[13:10] -  e; end else begin t0_0 <<= (c[c[1:0]] inside {7, [4:89]}) /  7; t0_1 &= t0_0; end end end endcase end end t0_0 =  t0_0[28:20]; t0_0 *= 9'(d) <<  'h5; begin casez (e[1:0] + 1) 4: begin begin if (~& ((f & 
c <<  6) >=  f[c +: 1])) begin t0_0[c[1:0] +: 3] += e  <<  ((h[c +: 2] ===  t0_0) <<<  8) >>  8; end end t0_0 =  a ===  /* x */ ^ f /* x */ !=  ~| t0_0; end 0: begin t0_0 =  {8'(~ (g &  t0_0))}; begin if ($unsigned(1'd0) >>  8) begin t0_1 <<<= g[14:1] inside {9, [3:50]}; t0_1 =  b // y + z
  *  (t0_1 %  5); end else begin t0_0[11] <<<= b; {t0_0, t0_1} =  h % 
      16
      ||  (c -  a ||  t0_1 <<  3) >>> 9; end end end 0: begin t0_1 =  16'd64504 >>  ((g ~^  5'b1110) ==  k <<  5) ^  & (c %  a); end 0: begin t0_1 >>= b; t0_0[10:5] =  byte'(1'b1) >=  (h >=  t0_0) >=  g[9:6]; end default: begin case (c) 6: begin t0_0[21] -= c[2:2] <=  ~^
g; t0_1 =
       (a <  g |  t0_1 >=  k |  t0_0) ^~  ~^ h[c +: 1]; end -2: begin t0_1 =  k >>>  8 ^~  {1{g}}; end 4'd7: begin t0_0 &= $signed(~  $unsigned(h)); t0_1[2:2] =
       g; end 5'd29, 2: begin t0_0 =  g // y + z
  !=  ((a	? e :  k) !=  (g  || g)) === 
      t0_1; t0_0 ^= (b===  e) >>  (a ^~  c[0:0]); end endcase end endcase end q0 <= {3'($unsigned({e[0]})), PU, e} ; end
  reg [31:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]][15:0] <= - (e >>>  1) ? a >>  2 :  ^ /* x */ (PI &&  g[15:11]); q1 <= m1[s3] >>> 1; end
  gf19_c2 u2 (.clk(clk), .x($signed(~| e) *  b <= (e >  e  >  (c <<  1 !=  h[29:20]))), .y((b ~^  s3[1]
      ||  b ? (b <<<  3) %  1 :  b /* x */ ^  (e[3] ^~ k))  ==  b <<  9), .v(q2[19:0]), .z(q2[23:20]));
  gf19_c3 #(4) u3 (.clk(clk), .x((f ? g[15:14] : (k || 	b) /* x */ ===  f) ? b ? c[3:3] <<<  3 :  a :  h), .y(e), .v(q3[19:0]), .z(q3[27:20]));
  logic [7:0] w4; always_comb begin w4 = h[31:27]; casex (c) default: begin w4 =  s3 %  5; end 4'bx1xx: begin w4 =  (d ==  d[3:3]) <  ~| (a <<<  w4 |  d); end endcase case (d[7:5]) 4'd5, 3: begin begin w4 += {6'(PI -  & f), 7'(k <  d ? g :  b)}; casez ({a, b}) default: begin w4[6:4] =  + (& w4 ? w4 :  '1 ||  s3[2:2])
      >=  +	PI; w4[c[1:0] +: 4] <<<= {PS, 2'({s3})} <<  1; end 2'b??: begin w4 =  e[5:2]; end 2'b?1: begin w4 = // y + z
   (h ? c ^  e[6:3] >>>  1 :	 g[a +: 1] |  k) <<<  ! h; w4[c[1:0] +: 4] >>= g  |  a inside {6, [0:79]}; end 2'b1?: begin w4[1] =  k +  ~| k; end 2'b01: begin w4 =  h[11]; w4[c[1:0] +: 1] <<<= signed'(s3); end endcase end w4[c[1:0] +: 4] =  (d <  k ? s3[1:1] :  f &  g[10:0]) %  7 >  s3; end 3: begin w4[7:5] |= e[2] -  f0(d, {s3}); w4 = // y + z
   g; end 3'd5: begin w4[6:6] *= (+ w4 ===  k[34:23] // y + z
  !=  d) >=   (w4 // y + z
  <  h) -  e	/  w4[0]; begin if (k <<<  9 >>>   6) begin w4[4:2] =  - ((c[3:3] &&  f[a +: 3]) ==  & c ~^  e[5:0]); end end end default: begin begin if (~^ (b  <<  b ===  h)) begin begin if ((20 ? ^ (16'shdc16*  b) :  c <=  // y + z
  c // y + z
  ? h:  b) *  (33'b110010011100000111011101001100 &&  h[28:25] ===  h ? s3 :  g)) begin w4 =  k; w4[c[1:0] +: 3] = e <<<  3; end else begin w4[1] =  {2{f}} &&  (d[d[2:0] +: 2] &&  - 'h59986a3b); w4 =  (h ||  12 |  signed'(a)) >>> (d &&  w4[d[2:0] +: 2]); end end end end end endcase end
  always @(posedge clk) q4 <= w4;
endmodule
