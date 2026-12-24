module gf1082(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output reg [32:0] q1, output reg [31:0] q2, output [7:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  shortint r0 = 1;
  always @(posedge clk) begin begin if (b) begin r0 <=  g ||  e
      >>>  4 ==  (c ||  3); end end q0 <= r0 ; end
  always @(posedge clk) begin : b1 automatic int t1_0 = d[7:6]  >>   d[7:2]; automatic logic [7:0] t1_1 = $unsigned(s3) >>  7; begin if (unsigned'(b)) begin case ({a, b}) -2: begin casex (s3) 2: begin t1_0[19] = // y + z
   (a !=  k >>  2) >>  9; end default: begin t1_1[d[1:0] +: 1] =  {b, k, PS} ? (g[12:4] ? s3 :  c) ||  $unsigned(d[1]) :  {e}; end endcase end -1: begin t1_1[6] =  c; end 2'd0: begin begin if ((k >>  k[1] // y + z
  ? d :  & // y + z
  b) !=  ! t5'(g)) begin t1_1 >>= c; end end begin if ($unsigned(! b)) begin t1_1 &= t1_1[a +: 2] ==  b <<<  5 ==  t1_1[5:5]; end else begin t1_0[28:28] =  t1_0 >>>  0 ? (b |  33'b101000010001111110110111011010011) ^~ 	d :  a  <= 
      t1_1[6:4]; t1_0 =  {2{h[28:17]}} << 	g; end end end endcase begin if (k[a +: 4] /  4'sd5) begin casex (e[1:0] + 1) 1: begin t1_0 =  ~ (| r0) >>  b; t1_1[5:5] =  9 ||  9'd254; end endcase t1_1 =	 a? t1_1!=  (c ||  1) :
       d[6:3] ==  '0 >=  t1_0; end else begin begin t1_1 |= d %  16 ? a // y + z
  :  14 -  (t1_1 -  e); t1_1[6:6] =  (|  d[4:0] + 
t1_0) /  5'd9; t1_0 =  1'd0 >>>  -
s3; end end end end else begin t1_0 >>>= 5 ^~  (h^~  e // y + z
  ? k[27:6] :  3'sh4); end end begin if (5'd0 >=  /* x */ (32'd1590647362 <<<  3 ^~ 
c)) begin t1_0[c[1:0] +: 3] >>= ! (b
<<<  a); t1_0 =  t1_1 &&  d; end else begin begin if (8'b101110 ==  d) begin begin if (t1_0[23] >= 10 >>>  6) begin t1_0 =	 0 *  | (f /* x */ ^~ s3[2]); end end casez (d[7:5]) 0: begin t1_1 =  ~& (~^ e); t1_0 = // y + z
   (8'shd6 ||  1'b0) +  h &  (PU ^~  c) +  (t1_0 ===  b); end default ; endcase end end begin if (- g[c] / 
1
      ~^ (t1_1 ^  b) ===  (t1_1 &&  k)) begin begin if ({PS}) begin t1_1 &= (r0 ~^  /* x */ a) &  t1_1 !=  t1_1; t1_0[14] *= {PS, PU}; end else begin t1_0 =  h[9]
      >  (t1_0[23:23]  ^~  2)  ~^ t1_0; t1_0 =  e	|  t1_0[21:14]; end end end end end end t1_1 =  h%  4'sd5; q1 <= 4'(h) !=  e[1:1] ; end
  reg [7:0] m2 [0:7]; always @(posedge clk) begin if (f[12]  |  f) m2[c[2:0]] <= & {a, 7'(k)}/  3; q2 <= m2[s3] * d; end
  wire [7:0] w3 = c ^~  $unsigned(s3[1]) ? c +  b ===  (c ? 'h2 :  d) :  a;
  assign q3 = a;
endmodule
