module gf1122(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [32:0] q0, output reg signed [32:0] q1, output reg [0:0] q2, output signed [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  shortint r0 = 1;
  always @(posedge clk) begin casez (c) 5'd2, 2: begin begin if ({k, e, 8'(PU)} +  (a >>  2)) begin case (c[1:0]) -2: begin r0 <=  f
      >>  e ~^  ~^ // y + z
  d; end 3: begin r0 <=  d +  g; r0[15:12] <=  {PS, c, a}; end -2: begin r0 <=  + (g ? d[4]	:  32'b11000011100110110011001011110); r0[c[1:0] +: 1] <= // y + z
   k[36:34]; end 3'd3, 2: begin r0 <=  c // y + z
  <<  1 ^~ k; end default: begin r0 <=  (k <<  2'b1 ~^  d) -  s3; r0 <=  {c, c, 5'(h >>>  3)}; end endcase end end begin if ($signed(e)) begin r0 <=  | h; r0[6:5] <=  g[8:1]; end else begin begin if (-  (b <  (s3 /* x */ ~^  c))) begin r0[10:4] <=  s3; r0 <=  (f <<<  // y + z
  h[g[4:0]] ^  g)
<<  8; end else begin r0 <=  h ? (e >=  a) >>>  (f ^~  e) :  - (e -  e); r0 <=  3'd4>=  (f[4] ? h :  e)>=  /* x */ b -  g; end end end end end 4'b?10?: begin begin if (PI <  (~ a >   h)) begin begin if ((f[10:7] ===  a) <=  ((a ^  3'd5) !=  e[7:6])) begin r0 <=  {a, PS}; end else begin r0 <=  b	>>> 
0; r0 <=
 c[0] -  e[s3]; end end r0[d[1:0] +: 4] <=  c >>>  c %  16; end else begin r0[12:7] <=  (d[6:2] ? g :  c ~^  a) <<<  6; begin r0 <= /* x */  s3[0] >=  k; r0 <=  a -  k !=  'h534683c2 >>  7 ? c[3:2] - 
15 ^~  {PS} :  g; r0 <=  s3 <<  6 ^  ^ c <<<  7; end end end end -1: begin r0 <=  c[2:2] +  b; r0 <=  h ^   a; end 4'b0?10: begin begin if ((s3 &  a) >>>  s3[1:1]) begin r0[15:6] <=  9'd489 ? {b, 6'(4'(g[s3 +: 1]))} :  g[7]; begin r0[8:8] <=  g %  8; r0[15:15] <= // y + z
   a |  g; r0 <=   33'sh185dbbd41 -  (g !=  f[c +: 2] |  s3[1:0]); end end end casex (e[1:0] + 1) default ; 4: begin begin r0[3] <=  f <<<  6; r0 <=  'h43515629*  $unsigned({k[37:15], h[31:7]}); r0 <=  ~^
      (s3 >>> 2); end end 1: begin case (d[7:5]) 5: begin r0 <=  {4{PU}} <<  ((e ? h  :  d[a +: 1]) ^  (9'sh57
      &&  h)); r0 <= unsigned'(d <<<  7); end 3'd3: begin r0[15:15] <=  c[3:1] &&  /* x */ a; end 4'd2, 1: begin r0 <=  h[25:1]; end default: begin r0 <=  int'($signed(d)); end endcase end endcase end default: begin r0 <=  c ||  ~& c ? b ? k :  g |  5'shd :  d; r0 <=  g[13:11] &&  d[4:0] ? c :  d[7:6] >>  0; end endcase q0 <= r0 + 1; end
  reg signed [32:0] r1 = 1;
  always @(posedge clk) begin begin if (($unsigned(b)  ~^  ~ g) >>>  6) begin r1[d[1:0] +: 1] <=  (c ~^ 
e) >>>  4; r1 <=  s3 ~^  $unsigned(g <= 	r0); end end q1 <= r1 ; end
  always @(negedge clk) q2 <= (32'd2648668718 &   c[3:3]) %  7 ? g :  r1;
  wire [35:0] w3 = d[6]
|  s3 -  h;
  assign q3 = 4'(h);
endmodule
