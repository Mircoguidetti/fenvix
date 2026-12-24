module gf112_c0 #(parameter N = 4, parameter signed [5:0] K = 15) (input clk, input signed [7:0] x, input [2:0] y, output reg [7:0] z, output [2:0] v);
  always @(posedge clk) z <= (x ^ y) + K; assign v = ~y;
endmodule
module gf112_c4 #(parameter N = 1, parameter signed [5:0] K = 6) (input clk, input signed [32:0] x, input [19:0] y, output reg [3:0] z, output [19:0] v);
  always @(posedge clk) z <= x + y; assign v = y >>> 1;
endmodule
module gf112(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [10:0] q0, output reg [31:0] q1, output reg signed [12:0] q2, output reg [0:0] q3, output [23:0] q4);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] z0; wire [2:0] v0; assign q0 = {z0, v0};
  gf112_c0 #(.N(3), .K(-5)) u0 (.clk(clk), .x(a	>>>  0 ^  e), .y(c
>>  // y + z
  2 ^~ 
      {e, g, f}), .v(v0), .z(z0));
  logic signed [0:0] r1; always @(posedge clk or negedge rst_n) if (~rst_n) r1 <= PS; else begin if (d[7:7] -  ($unsigned('h6685858b) &&  b <=  g)) begin r1 <=  e; end else begin case (c[1:0]) default ; 2'd1: begin r1 <=  ((k ? e[7:7] :  s3) === 	b) >  (e[6:6]  >>  5 ^~  h); begin if (k) begin r1 <=  {g}; r1 <=  $signed(b) <=  f == 	k; end end end endcase r1 <=  4'd9; end end
  always @(posedge clk) q1 <= r1;
  always @(posedge clk) begin : b2 automatic logic [69:0] t2_0 = k[33:12]; automatic logic [30:0] t2_1 = b <<<  7 ||  {PS, PS}; t2_1 =  32'd2374156641; t2_0[20] |= d[1:0] +  {a, PS}; begin if (h[0] && r1) begin casez (d[7:5]) default: begin t2_0 =  ^ t2_1; end 3'b0?0: begin t2_0 >>= ! f[d[2:0] +: 3]; end -3: begin t2_1[18:14] =  r1; t2_1[17:17] =  a; end endcase end else begin begin if (t2_1 !=  (c &&  t2_0) ===  ~^ (s3 -  s3[1:0])) begin t2_1 =  |33'd332706186; end end end end q2 <= (k ? t2_0 /  7 :  f) %  1 ; end
  always @(posedge clk) begin : b3 automatic logic signed [2:0] t3_0 = s3	>=  /* x */ e[3:3]? 4 &  r1  ~^ h:
       e ^  s3[1]; automatic logic signed [69:0] t3_1 = (d >>>  3 ~^  h) *  {4{h[31:23]}}; begin if (r1 %  /* x */ 2 !=  ~^ s3) begin casex (e[1:0] + 1) 1: begin case (d[7:5])  4'd6, 0: begin t3_0 &= (e[3:3] <<<  1) -  $unsigned(t3_0[1:1]  >>  9); end endcase end 4: begin t3_0 =  (t3_0
      &&  c) /  4; t3_0 = 13 <<<  7; end 3: begin t3_1[55:12] =  h ? d // y + z
  :  ~& g; end 2: begin t3_1[c[1:0] +: 4] =  f <<  8; end endcase case (c[1:0]) 3'd3, 3: begin case (c) 5: begin t3_1 =  & b; t3_1 =  g -  ((g ==   33'd176803051) >=  s3); end 4: begin t3_1 =  f[8:8]; t3_1[57:35] =  b; end default ; endcase end default: begin case (c[1:0]) default ; 5: begin t3_1 =  a |  {t3_1[a +: 1]} &&  (b == d ||  $signed(k)); end 2: begin t3_0 =  t3_0 /* x */ %  5'd9 / 	5'd9; end 3'd2, 1: begin t3_1[c[1:0] +: 1] <<= (h ^~  r1) <=  /* x */ t3_1 ? {d[7:7], d} :  t3_1; t3_0[1:0] >>= f -  d ===  /* x */ (r1 ? ~
      g :  h /  3); end 2'd2: begin t3_1[64:35] -= (b ~^ 	h /  8) !=  k[35:23] >=  (k[11] ==  a); t3_0 &= $unsigned(e[6:6]) <<<  4 ||  e; end endcase begin if (k[a +: 2] ? t3_1:  8'sh40) begin t3_0[1:1] =  | r1 >>>  9; t3_0 =  ~^ {1{f[12:6]}}; end end end endcase end else begin begin case (c) 4'd4: begin t3_0[0] =
       b; t3_1 =  c; end default ; endcase case (c[1:0]) 1: begin t3_0 <<<= ^	(~^ g) >  (f
      &  (d[6:3] ? a :
       s3[1:1])); end 3'd6, 2: begin t3_1[59:17] =  e
>>> 
h[c +: 1]; end 2'd3: begin t3_0[0:0] =  e[4:0] +  /* x */ t3_0 ? ~^ t3_1 :  f; end -2: begin t3_0 =  ^ (g * 
      (d %  4)); t3_0[0] =  (9'shde ~^  s3) >  (9'sh8f >=  d[c[2:0]]) ? {f[d[2:0] +: 4], 5'(a <<  h[21:21]), e} :  | t3_1[50]; end default: begin t3_0[1:1] =
 (a ? byte'(15) :  t3_0) >=  (33'b1100110111100100110010011110100 >  'h2 >>>  9); t3_1[30:23] =  ~& $unsigned(a); end endcase end end end t3_1[20] =  k[31] <<  4 <<<  5 >=  (a >=  (c ^~  // y + z
  'h75e19288)); begin if (d[d[7:5]] *  (unsigned'(t3_1) %  5'd9)) begin t3_0 =  {t3_1, PU, k}; begin if ({PU, k}) begin t3_1[57:49] =  r1 *  a ===  $unsigned(33'd2762424082) <<<  6; t3_0 =  {e, PS}; end else begin begin if (d[7:6] -  (9 |  r1)) begin t3_1 =  t5'(g); end else begin t3_1 |= a; end end end end end end q3 <= ($signed(e[d[2:0] +: 2]) -   32'shfcfc650f) *  // y + z
  r1 ; end
  wire [3:0] z4; wire [19:0] v4; assign q4 = {z4, v4};
  gf112_c4 #(.N(1), .K(-7)) u4 (.clk(clk), .x({r1, PU}), .y(20'('1 >>>  4 && d  >=  r1)), .v(v4), .z(z4));
endmodule
