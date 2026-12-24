module gf2107_c3 #(parameter N = 7, parameter signed [5:0] K = 2) (input clk, input [32:0] x, input signed [7:0] y, output reg [15:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y - x;
endmodule
module gf2107(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [7:0] q0, output reg signed [0:0] q1, output signed [63:0] q2, output [23:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [3:0] f0(input [3:0] x, input signed [2:0] y); reg [15:0] t; t = 32'd3895302694	^~  c; casex (s3) 3'b?0x: begin begin if (h) begin casex (s3)  3: begin t |= (1 && b) *  x; t =  k <<<  0; end 4'd3, 2: begin t[d[1:0] +: 2] =  ((d ? k :  h[23]) +  {b, 3'(PU), x}) %  4'sd5; t =  ($unsigned(g) /* x */ ? {g, a} :  g[15:0] |  e[4:3]) +  s3[1]; end endcase begin if (f >>  (d /  5'd9 <<  6)) begin t[d[1:0] +: 4] <<<= 33'sh8fac9177 !=  (k &&  f[s3 +: 1]) *  a; end end end else begin t = // y + z
   x[3:0] // y + z
  ? f :  a; end end end 3'bx1x: begin begin if (10 >  g // y + z
  <<  4) begin t[0] ^= & ('h1 >=  e
>  d); t[4:1] =  $unsigned({PS, PU, PS}); end else begin begin if (d) begin t = ((k &  16) >   f) // y + z
  <<  ((s3[0] ||  f) >>>  a); t[1] >>>= b // y + z
  <<  g; end end t =  t <<<  2; end end end default: begin t[14:6] =  k <<  // y + z
  5; end endcase case (c[1:0]) 2'd2: begin casex (d[7:5]) 3'bx0x: begin case (d[7:5]) 6: begin t =  (e &  x) %  4 ===  (t[d[2:0] +: 3] ^  b ^~  a); t[15:13] =  a & 
f[s3 +: 1]; end 3'd2: begin t[c[1:0] +: 3] &= a; t =  {4'(a)}; end 4'd8, 1: begin t[15:15] =  2'b10 &&  d >  c; end 1: begin t =  ~ (c - a) !=  ~| e %  2; end endcase begin t =  y ==  x ? (b ||  s3) ===  (h ? d[4:4] : x) :  ^ (h ? e[7:5] :  s3[1]); t <<= b / 
      3'sd2; t[13] =  x // y + z
  +  f &  (9 ? g	:  f) >>>  3; end end 0: begin begin if ((b /* x */ &  f) != 
b) begin t =  {2{t}}; end else begin t[6] =  ~& (& x[2:0]) <=  a; end end casex (e[1:0] + 1) 3: begin t ^= 18 ||  e[s3] >>>  9; t[10:10] =  $unsigned(b) ? y[1:1] +  s3 : /* x */  f; end default: begin t ^= ! t; end endcase end default: begin t =  $unsigned((s3[1:1] ? c :  k[1:1]) +  (c ==  a)); end endcase end default ; endcase if (a) return e >>>  1; return t; endfunction
  function automatic signed [7:0] f1(input [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = f[d[2:0] +: 4] *  (c ^  8'b11000010 |  t); t =  ^ $unsigned(t[6:6] *  x[d[2:0] +: 4]); if ((a !=  /* x */ (h ^  c)) <<<  k) return ~| (t &&  (e ? x :  3'd1)); return t; endfunction
  reg [31:0] m0 [0:7]; always @(posedge clk) begin if (a <<<  4'sh7 >>  k[15]) m0[g[10:8]] <= h[d[4:0]] <<  0; q0 <= m0[s3] >>> 1; end
  always @(negedge clk) q1 <= ^ (d ? e :  b) |  d *   g <<<  e;
  wire signed [35:0] w2 = $signed(~| a ^  c);
  assign q2 = s3 &  (d
+  s3 // y + z
  ? k :  b);
  wire [15:0] z3; wire [7:0] v3; assign q3 = {z3, v3};
  gf2107_c3 #(.K(9'sh70)) u3 (.clk(clk), .x(f1($unsigned(e), d +  1'sh0) <  - f), .y(~ c), .v(v3), .z(z3));
endmodule
