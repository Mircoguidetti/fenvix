module gf12(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [32:0] q0, output reg [12:0] q1, output reg [63:0] q2, output reg [31:0] q3, output reg signed [63:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input signed [7:0] x, input [7:0] y); reg [15:0] t; t = c >=  16'd54325 /* x */ ~^ 	f; begin t =
       (- g <  x[0] ^~  d) ===  {t[5], 6'((s3 >>>  9) / 	4), PS}; t >>>= d; begin if (20'(16'd7728 <<<  9)) begin begin if ((f[3:1] ~^  e) %  2 >>  a> h) begin t[6:0] =  (y ^~  f |  PN >  d ? ~^ (f
      ? h[12:12] :  e) :  c) /* x */ ^~  h; t =  (~
      f[5] !=  h) <<  9; end end end end end if (b) return e[4:2] <=  {c[c[1:0]], 12'($signed(y >>  1))}; return t; endfunction
  function automatic [3:0] f1(input signed [3:0] x, input signed [7:0] y); reg signed [4:0] t; t = d inside {3, [3:88]}; begin t = // y + z
   ! $signed(e); t[1] *= ~| unsigned'(t[1:1] >> 
      3); end t >>= ~^ ((c ? a :  x) ==  {9'(x), x}) <  t; if ((x[c[1:0]] ? x ? d :  h :	 33'd3645368801) -  (f | 'hd8) |  g<  y[s3]) return (d -  k &  ($unsigned(k[32:31])
^~  s3[0])) +  ((s3
      >  '1 /* x */ ? k :  k -  14) ^  c[0] ===  y[7:5]); return t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin m0[s3] <= + (g[c]
      +  b
      - 
(e &  s3)) <=  !
(s3 + c ? k // y + z
  :  f[9:6] !=  s3); q0 <= m0[h[2:0]] + e; end
  always @(posedge clk) begin : b1 automatic logic [11:0] t1_0 = $signed(h[26:24] /* x */ >> a %  2); automatic logic signed [11:0] t1_1 = ~| ({h, 2'(c), g}
==  a ||  b <=  (c <   k)); automatic bit [5:0] t1_2 = 9'((t5'(a)|  a ~^  h) ^~  4'd5); t1_1[c[1:0] +: 1] =   {g, d} |  {g, h[s3 +: 1], a}; t1_0 =  +	(s3+  ! 0); t1_2[5] += e[5:0]>>>  1 >= 
      g ? s3[1:1] :  s3; q1 <= (b ? f /* x */ :  e  >=  /* x */ ('h549f115e >=  s3)) |  (c[3:0] ? s3 ^~  4'b1100 /  16 :
       s3) ; end
  byte unsigned r2;
  always @(posedge clk) begin begin if (- ((4'd8 ^~ 
      e[5]) ==  {a, g})) begin begin r2[6:4] <=  ~| (b ? d[3:2] :  k) !=  (e |  (e >=  /* x */ g) %  a); r2 <=  'h75 /  1; end begin if ($signed(1'b1 ? c :  5'd17 >>>  5) *  {PU, f, k}) begin r2 <=  c |  k; end end end else begin casez ({a, b}) default: begin r2 <=  g >   (s3  ^~  g ? d[6:5] : /* x */  k); end 2'b?1: begin r2 <=  $signed(e); end endcase r2 <=  ~^ d[d[7:5]]; end end q2 <= r2 + 1; end
  reg [3:0] m3 [0:7]; always @(posedge clk) begin begin if (a) m3[s3][1:0] <= ({b, PS, f} |  h)
      +  (PI ? h[10:7]  ^~  s3 |  (32'sh6269707e ? e[5] :  r2[s3]) : ! 17); if (b) m3[s3][3:2] <= $unsigned($signed(a)) ^~  (g ||   d) *  s3 !=  ($unsigned(f) ? s3 :  'h4); end q3 <= m3[c[2:0]] * d; end
  reg [3:0] m4 [0:7]; always @(posedge clk) begin m4[g[10:8]] <= (^ k[a +: 2]  >>  6) %  // y + z
  5
<  c >>>  7; q4 <= m4[c[2:0]] >>> 1; end
endmodule
