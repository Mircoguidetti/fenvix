module gf1044(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [3:0] q0, output signed [3:0] q1, output reg [3:0] q2, output [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic [9:0] f0(input [10:0] x, input [2:0] y); reg [4:0] t; t = (y <<  6 &  g) *  (b >=  // y + z
  b); t[4:4] =  ^ y ? d :  s3; t =  y; begin if (| t) begin begin if (f <<<  ^	k ==  !
d[4:3] /  3'sd2) begin t =  s3 <  e[c[2:0]]; begin if ((h[16] ~^ 
      d) <=  g[a +: 1]) begin t -= (c <<  9 ? h <<<  g[c +: 1] :  e ||  g) ==  {1'(g), d[0:0], x}; end end end else begin case (e[1:0] + 1) 2: begin t =  y[1:0] ^~  y %  5; end 4: begin t =  f[1:1] ==  g; t =  x !=  {k}; end 2: begin t =  ~& ((e ? 16 :  d) -  k); end 3: begin t =  ~^ t[4:4]; end default: begin t <<= (b&  g ||  h) <<  6; end endcase end end case (d[7:5]) 4'd9, 2: begin t =  (g ||  k >=  t) ^  + h !=  /* x */ h[24:17]; end -3: begin case (e[1:0] + 1) 2: begin t -= t; t =  ! signed'(f); end 3: begin t -= 10; end 2: begin t *= {12'((b ? 16'b1010001000011000 :  4'sh5) ^~  b), a, t}; t =  $signed(g	%  7) !=  y; end default ; endcase begin if ((c &&  32'd2370122133) * 	s3[2]) begin t[3:1] =   e[7:2] ? unsigned'(b) ~^  k // y + z
  :   e; end else begin t = // y + z
   & (k[36:36] <<<  7); t += ~^ (x <=  f  >=  c *  g[11:8]); end end end default: begin t =  (4'sh3 >>  a ? k	:	 a ^ 
      c[1:1]) +  (h -  f <=  (h ? a :  e[s3])); end endcase end else begin t =  g -  {3{x}}; t <<<= s3[0:0]; end end f0 = | {PS, f}; endfunction
  function automatic signed [9:0] f1(input [10:0] x, input signed [2:0] y); reg signed [4:0] t; t = y >= 	(20'(k) < 
a); t[2] |= int'(g %  3) >=  y; begin if ((a
      >  'h70c5ce6e ? c <  8'sh85 :  11) <<  4) begin begin if (- (t || 
y) +  h[24:5]) begin t &= y >>>  ($unsigned(8'd160) &&  // y + z
  4'b1); end end t[1:1] =  (t ? a :  e[a +: 4]) <<  9 >=  s3; end else begin t[3:2] &= (g[1] ^  a) ===  (32'sh7e8ecf76 <  k[4]) >>  (s3 <=  a); end end if ((~^	y<=  t) -  8'd248) return ^ e[7:1]; return t; endfunction
  wire signed [19:0] w0 = $unsigned(d) <<<  g +  b;
  assign q0 = 3'b111;
  wire [2:0] w1 = w0 <<<  $unsigned(a);
  assign q1 = w0 %  7;
  bit [5:0] r2;
  always @(posedge clk) begin begin if (b <<<  {4'(byte'(w0)), 9'(w0 ~^ 	a), d}) begin r2 <=  a ^  a; begin if (w1  ^ 
f) begin case (e[1:0] + 1) default: begin r2 <=  (e[6:2] >=  d ||  PN %  // y + z
  1)  !=  w0; end 1: begin r2 <=  w1[2:2] ^~  (s3	|  f); r2[4:4] <=  (a ===  b) <<<  5
      >=  (~^ g[9:6] ===  (c !=  d)); end 2: begin r2 <=  (7 >>  3) *  ((e? s3[2:0] :  w0[d[2:0] +: 4])	+  w0); end 0: begin r2 <=  s3[0]; end endcase end end end else begin r2[4:2] <=  ^ e; end end q2 <= r2 + 1; end
  wire signed [2:0] w3 = PU <=  33'd7804668505 >  (h <  r2) // y + z
  >>>  w0;
  assign q3 = {w1[0], PU};
endmodule
