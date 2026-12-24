module gf1056_c1 #(parameter N = 6, parameter signed [5:0] K = 4) (input clk, input [8:0] x, input signed [7:0] y, output reg [3:0] z, output [7:0] v);
  always @(posedge clk) z <= x * y - N; assign v = y >>> 1;
endmodule
module gf1056(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [63:0] q0, output [11:0] q1, output [12:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [3:0] f0(input [7:0] x, input signed [2:0] y); reg [8:0] t; t = {12'((d ? 4'sh1 // y + z
  :  x) ? f :  e[2:2] /  16), k}; t =  h *  c; t =  y <<  b; t <<<= c; f0 = c >>>  1 &&  g[c]; endfunction
  function automatic signed [9:0] f1(input signed [10:0] x, input signed [2:0] y); reg signed [15:0] t; t = - (f
%  4); begin if (+ a >>  7) begin t <<<= ({f, g, PS} ? h[c +: 2]  :  3'sh6) ? t : // y + z
   s3; casez (c[1:0]) 2'b01: begin begin if (4'd10 >  (d !=  d ||  f[s3 +: 2])) begin t =  (t ~^  d) +  (f ^~  9'sha5 ? b ^~  f : // y + z
   x); t[2] =  $signed(a -  y[2])|  {t}; end end end -1: begin begin if ($signed(f <<<  0)) begin t = // y + z
   (a ? 8'd144	:  6) <<  8 ^~  g; end end end endcase end else begin t =  e %  16; case (s3) default: begin begin if (~^ e +  f) begin t[12:12] =  d; t <<= PS <<<  5; end else begin t =  e <=  ~
b &&  (20'(g) &&  g); end end end -1: begin t =  k[39:39]; casex (d[7:5]) 3'd3: begin t[14:11] =  y <=  f; t >>= -
      d -  ~& (h[15:2] ==  t); end endcase end 4'd13, 2: begin t[13] =  ~& 'h7; end -1: begin casez (e[1:0] + 1) 0: begin t ^= $unsigned(a); t[6] =  a; end default: begin t =  3'sh5; end endcase case (c) 6: begin t =  e <=  (t[c] || 
c <=  7); end 5'd24, 2: begin t[d[1:0] +: 2] -= t; t[8:6] =  PN; end -2: begin t[2] <<<= g; end 4'd10: begin t <<= a &&  (y |  b)	<<  7; end default ; endcase end endcase end end t[10:7] =  c &&  s3[1:0]; if ((d[c[2:0]] |  5'd20) + (h -  x[s3 +: 2]) |  h) return s3 ==  g[12:12]; return t; endfunction
  logic signed [7:0] r0;
  always @(posedge clk) begin begin if (f[s3 +: 1] !=  c[3:3] >>> 
3 |  + e) begin r0[c[1:0] +: 1] <=  $signed(f |  a ===  f[11:8]); begin if (d[6:4] >>  5 >>>  9) begin begin r0 <=  ~&	b; end r0 <=
       ^ (& $unsigned(4'd7)); end else begin begin r0 <=  (c <<<  7) %  4'sd5; r0 <=  3'd3 ||  ! (1 /* x */ ~^   k[39:26]); end casez (c) 5'd21, 1: begin r0 <=  '1 ~^  d ^  (33'b10101110101011110111111011010110 ||  b); r0 <=  s3 ? s3 :  a < 
      6; end 4'b00?1: begin r0 <=  c <<  8; end -1: begin r0 <= // y + z
   f >>  5; r0 <=  h[29:23] |   (b ||  k[c +: 2]); end endcase end end end else begin case (c[1:0]) 3'd1, 1: begin case ({a, b}) 2'd1: begin r0[4:3] <=  c; end -2: begin r0 <=  g ? 5'd26 ? d[3:0] <<<  h :  g |  h :  $unsigned(b); end 3'd2, 2: begin r0 <=  ^ f ^ 
      a; end default: begin r0[7:7] <=  s3 >=  (k ^  s3) &  (a ? 20'(d) :  PU +  13); end endcase end 3'd2, 2: begin begin r0 <=  (d /  5'd9 << 2) +  f; r0 <=  k; r0 <=  2 <= b; end r0 <=  (2'b1 ? b :	 e ==  f) // y + z
  > (h[30:30] /  2 <  f[8:7] /  8); end default ; endcase r0[2:2] <=
       f[s3 +: 4] >=  20'(g[14:13]); end end q0 <= r0 + 1; end
  wire [3:0] z1; wire [7:0] v1; assign q1 = {z1, v1};
  gf1056_c1 #(.N(12), .K(-5)) u1 (clk, k %  1 <=  | f, 4'((k ^~  /* x */ PU) >>  6), z1, v1);
  wire signed [35:0] w2 = - f ===  k ==  // y + z
  (k <=  b ||  k);
  assign q2 = g[a +: 1] -  ((1 ? 32'b11110010111100011011110011100010 :  e) ==  15);
  wire [35:0] w3 = {12'(a ==  b ? s3[0] :  k), w2[d[2:0] +: 1]};
  assign q3 = $signed(~& (h ||  g));
endmodule
