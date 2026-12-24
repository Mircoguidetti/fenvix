module gf1045(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output signed [12:0] q0, output reg [12:0] q1, output reg [3:0] q2, output signed [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [2:0] w0 = h[a +: 2] <=  PI *  d;
  assign q0 = ~| (- f) ? s3[2:2] :  (b &&  d) ==  11  >=  k;
  always @(posedge clk) begin : b1 automatic logic [7:0] t1_0 = {4{PS}}; automatic bit [5:0] t1_1 = 'h99 ==  b; begin if (9'({4{f}})
+  (f[c +: 1]%  1 /* x */ ~^  e !=  h)) begin case ({a, b}) 3'd3, 1: begin t1_1 =  h +  -k[c +: 4]; t1_0 ^= k; end default: begin begin t1_1 =  (a &  w0 ===  d) ===  {PU, e, f}; t1_0 =  {t1_0, g}; t1_0 |= 4'(3'sh7); end end endcase end else begin t1_1 =  f !=  ~| unsigned'(a); end end t1_0[6:6] =  11||  33'shde347738 >= 	(d[2:1] ~^  w0); q1 <= a <<<  8 ; end
  reg [7:0] r2;
  always @(posedge clk) begin begin if (e) begin case (c) -2: begin casex (d[7:5]) 3'bx?x: begin r2 <=  ((k &&  s3) ^~  k[c +: 1]) ===  g <<<  5; r2 <=   e /   3'sd2 &&  (s3 <  f[d[2:0] +: 1] &&   byte'(d[d[7:5]])); end -3: begin r2 <=  ((f[a +: 1] ? e // y + z
  : // y + z
   k) |  h) >>  5; r2 <=  a; end 3'b?00: begin r2[5:5] <=  (f >>>  // y + z
  5	<=  c) -  e; end 3'b0x?: begin r2 <=  ~^ (! b); r2 <=  a; end default: begin r2[4:3] <=  d; r2 <=  s3[2:0]; end endcase end default: begin casez ({a, b}) default: begin r2[4:1] <=  signed'(e); r2 <=  h; end 2'b1?: begin r2 <=  (e[d[2:0] +: 3] &&  e)  ~^  d; end endcase end endcase end end q2 <= r2 ^ d; end
  wire [35:0] w3 = h;
  assign q3 = $signed({c, r2}) <=  (r2[d[2:0] +: 1] &&  g);
endmodule
