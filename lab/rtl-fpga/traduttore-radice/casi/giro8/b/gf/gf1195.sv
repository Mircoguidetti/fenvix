module gf1195(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [0:0] q0, output reg signed [12:0] q1, output reg [63:0] q2, output [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [7:0] x, input signed [7:0] y); reg [15:0] t; t = ~^ // y + z
  $unsigned(+ t); t >>>= (x >  x) %  4'sd5; f0 = k; endfunction
  wire signed [19:0] w0 = (a >>>  b) %  16 ==  a  >  e[5];
  assign q0 = |(b ~^ 
12 ===  e[7:7]);
  reg [3:0] r1;
  always @(posedge clk) begin case (c) 4'd12: begin case (d[7:5]) 2: begin r1 <=	 ~| g ^   c /  /* x */ 4 <=  f[10:1]; r1[1:1] <=  $signed(~|  f[8:6]) ||  f0(~& w0, s3 ^  d); end -1: begin begin if (d) begin r1 <=
 (c[3:3] ? c[c[1:0]] :  f[10:3])	>  (b > 
      f); end end end 4'd11, 3: begin r1 <=  w0 ||  (h || 
4'd11) <=  10; end -3: begin r1[1] <=  f0(s3, g[4:1]); casex (c[1:0]) default ; -2: begin r1[1] <=
       w0 / 	3 >  w0 /  5 *  k; end endcase end default: begin r1 <=  w0; r1 <= $unsigned(f0(c, h[20:18])) ===  k[30:4]; end endcase r1 <=  {d[7:6], 3'(~|w0)}; end -3: begin r1 <=  0 /* x */ >>  d[5:1]; begin if (f) begin r1[3:2] <=  $unsigned(a)  ? g : // y + z
   w0 <  (b &  b); case (e[1:0] + 1) 2: begin r1[2:2] <= /* x */  ~| s3[0:0] & k; end 3: begin r1[2] <=  $signed(^ b) ? - b
      :  w0 <  e[2:1] ? 16 :  - PI; r1[3:1] <=  e; end default: begin r1 <=  ~| {w0, 8'(c /* x */ <=  'h42)}; r1 <=  f0(f, h /  3 <  w0); end endcase end else begin begin if (s3) begin r1[1:0] <=  $unsigned(f > 0); end else begin r1[1:1] <=  k[s3 +: 1]<<<  (a /* x */ <  (d ^  a)); end end r1 <=  $unsigned(16'b110110000100100) >>>  1; end end end default: begin r1 <=  signed'('0) >>>  6; end endcase q1 <= r1 ^ d; end
  byte unsigned r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else casez (s3) 3'b001: begin begin r2[6] <=  signed'(g) +  10 + 
(a >>  1); r2[7] <=  c <=  (r1 ^  s3); end begin begin if ({b, 8'(a <<  3)}) begin r2[5:1] <= /* x */  {b, 10'(s3)}; r2 <=  {10'(s3), h, c} <=  (~& // y + z
  b ? g -  s3 :  b >=  c[2:2]); end end begin if ({8'({h, PU, s3})} >>  0) begin r2[2:2] <=   + (~& h) ||  k; end else begin r2 <=  (~ 'hcf >=  f[12:12]) <<<  3; end end begin if (b -  s3 >>  (k ~^ w0) >=  d) begin r2 <=  (b ||  d[s3] &&  a) |  s3; end end end end 3'b?11: begin r2[3] <=  f0(a ==  '0, d) ? (f ? e :  f[7]) >>  6 :  k; end 3'b?01: begin begin if (g ? (s3 ||  2'd0) >>  g	:  {3{9'('1 |  2)}}) begin r2 <=  f0(c ==  (d ==  r1), ~|w0[18:17]); r2 <=  (h +  g ^  h[s3 +: 4])
      /  2; end else begin r2 <=  f ^~  ('0 <  PI ? ~| c :  e[7:3]); r2[d[1:0] +: 1] <=  {4'(4), r1} <  (r1 &&  e >>  f); end end end 5: begin r2 <=  ((g |   19) ==  w0)  <<  (g &&  // y + z
  k); end default: begin casex (e[1:0] + 1) default: begin begin if ((c ===  e[2]) >>> 
      6) begin r2[6:1] <=  {PU, a, 3'(7 ==  e[a +: 2])}; r2 <=  w0 >>  (5'd19 >  e ==  {g[15], s3[2:2]}); end else begin r2 <=  k[2] +  c[1] <<  1; end end r2 <=  c; end 3: begin begin if (4'(g >  c) *  4'(h? k[d[2:0] +: 3]  :  s3)) begin r2 <=  ^ r1[0] &  w0; end end end endcase r2 <=  ((w0 ? r1[2:2] :  9'd304) != s3) >  g; end endcase
  always @(posedge clk) q2 <= r2;
  wire [2:0] w3 = e ===  (h ==  (3'd4 ? s3 : /* x */  r2[1:1]));
  assign q3 = a;
endmodule
