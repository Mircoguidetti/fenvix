module gf1025(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [12:0] q1, output reg [32:0] q2, output reg signed [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic signed [0:0] r0 = 0;
  always @(posedge clk) begin begin if (a >=  2'd3 !=  (a &  h /* x */ -  /* x */ PS)) begin begin begin r0 <=  t5'(d); end begin if (c  >>  /* x */ 3 !=  b ? k %  // y + z
  4'sd5 :  f) begin r0 <=  {c, k, 10'(!	(h <=  h))}; r0 <=  {2{k}} *  (g ||  k[36:23]); end else begin r0 <=  e; r0 <=  g; end end r0 <=  s3[2:1]; end r0 <=  (b -  e ~^  (a ? b :  f)) <<<  e; end else begin r0 <=  -	e; begin if ({9'({PU})}) begin begin if (h <  h) begin r0 <=  (g ~^  ! s3) << 6; r0 <=  f +  (k[17] >  'h7d143414); end else begin r0 <=  (g &   f) <=  (c[2] &  d[5:1]); end end end else begin r0 <=  $signed(c+  (a |  a)); begin if (h) begin r0 <=  f	>>>  (k ===  s3) ? 1'sh0 :  h[6:0] *  d <<<  5; r0 <=  - {9'($signed(k))}; end end end end end end q0 <= r0 ^ d; end
  logic signed [30:0] r1;
  always @(posedge clk) begin begin if (4'(int'(c))) begin r1 <=  {PU}; end end q1 <= r1 ; end
  logic [7:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= PS; else casex (s3) 3'b011: begin r2[d[1:0] +: 1] <=  a; r2[4] <=  ^ d >>>  5; end default: begin case (c) 5'd15, 2: begin r2 <= /* x */  $unsigned(h); begin if (byte'({4{r0}})) begin r2[6:4] <=
 t5'(& k); r2 <=  b
      <=  r1; end else begin r2 <=  d /  // y + z
  3; r2 <= // y + z
   r1 &  r1; end end end 5'd22, 1: begin r2 <=  e[a +: 1]; casez (d[7:5]) -2: begin r2[0] <=  (r0 >  k ? {3{1'(h[27:6])}} :  h) ~^  r1 <<  1; r2 <=  $signed(r0 <  {PU, r0}); end 3'b00?: begin r2[1] <=
       a; end 3'b?1?: begin r2 <=  f[a +: 4] %  8 ==  (c +  k ||  r0); r2[2] <=  f <<<  9 >  {b}  >>  2; end 3'b1?1: begin r2[4] <=  h[s3 +: 2]; r2 <=  $unsigned(b) >  e <<  7 <=  k *  k; end default ; endcase end 4'd9: begin r2[c[1:0] +: 4] <=  'h7abb944d; end default: begin casex (s3) 3'b011: begin r2 <=  ((8'd74 ? g :
 s3) <<<  3) +  d[7:5]; end 3'b???: begin r2 <= // y + z
   s3[1:0] ? h :   r0	&  (g &  a); r2[7:6] <=   &  (+ (d	<=  // y + z
  k)); end default: begin r2[5:1] <=  k[2] /  3; end endcase begin if (g[12:6]) begin r2 <=	 s3; r2[c[1:0] +: 1] <=  ~ // y + z
  g; end end end endcase casex (c[1:0]) default: begin casex (s3) 3'b01x: begin r2 <=  s3 >>>  9; r2[2:0] <=  e[5:4] -  ('1 >=  ~^ h); end 3'b?01: begin r2 <=  | ((f ? f[9] :  e) ? e // y + z
  << 
      2 :   13 |  33'sh70daa119); end default: begin r2[5:5] <=  d /  1; end endcase begin if (e) begin r2 <=  {3'(h)}; end end end 2'b11: begin begin if (s3) begin r2 <=  (c[3]	%  4 /* x */ <=  g) // y + z
  <<<  2; end else begin r2 <= // y + z
   g &  r1; end end end 2'bx1: begin r2 <=  b /* x */ >  h ? 2'sh3 :  b &&  a; r2 <=  - (c ? a &&  e :  r0); end endcase end endcase
  always @(posedge clk) q2 <= r2;
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = | // y + z
  (f[6:3] !=  2'd1 ||  k ===  g[15:11]); begin t3_0 =  $unsigned({e}); end begin if ('0 // y + z
  == 
      h ===  // y + z
  (6 == 	r1) >>>  8) begin t3_0 =  $unsigned(g ==  g); end else begin begin if (r2[c[2:0]] !=  t3_0[0:0]) begin t3_0 =  20'(h); t3_0[6:6] *= ^ 32'b100000101100100111010001000 ~^ r0; end else begin case (c[1:0]) 1: begin t3_0 =  6 ? d	:  s3; t3_0[4:3] |= PS ==  k; end endcase t3_0 =  |  $unsigned(5'sh4); end end end end q3 <= (h // y + z
  ? a	:  t3_0 ^  r2[4]) ? c ~^  k :  & (e[d[7:5]] >>  4) ; end
endmodule
