module gf1086(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [31:0] q0, output reg signed [63:0] q1, output reg signed [63:0] q2, output signed [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [9:0] f0(input [10:0] x, input signed [7:0] y); reg signed [4:0] t; t = h; t =  x; if ((~& f &  /* x */ (y ^  2'd2)) -  (x >= 
      (x[9:7] &  g))) return (x[6] <<  2 ? y :  b) >>  7; return t; endfunction
  function automatic [7:0] f1(input [3:0] x, input [2:0] y); reg signed [15:0] t; t = g ? k[c +: 3] :  a >  k; begin if (17) begin t[12:4] =  (g ==  s3[1:1]) *  (c[3:3] ^  x); end else begin begin if (5 ~^  t[15:13] <<  c  >= (e[d[7:5]] <  y[2:1])) begin begin if (int'($signed(x))) begin t =  e /* x */ >>  4; end else begin t =  c[2:2] ===  (16'shd3f5 ? e[7:7] :  g); t =  g	? (b ^  b) *  (t !=  x) : {g, b, PU}; end end t >>= ! {k[s3 +: 2], y[2:0]}; end else begin t[10:10] -= h ? y[2] >> 
0 :  $signed(16'b1100101000101000) ^~  b // y + z
  /  5; end end begin if ((3 ||  x ? 7 :  6) &  (0 ||  f[12:12])) begin t[8] |= b; t[5:2] *= $unsigned(k) /  3'sd2; end else begin t[11] =  ~^ ((c ? 1 :   s3) +  0); case (s3) 3'd5: begin t >>>= 3'sh6 !=  16 ===  (18 +  c &  c); end 3'd3: begin t[12:0] =  y; end default ; endcase end end end end t =  {k, f[11:2]}; f1 = (h -  k ^ 
e) &  (d
      ? t
      <<  3 // y + z
  :  x); endfunction
  wire signed [7:0] w0 = s3;
  assign q0 = ^ s3 >   (g >=  a);
  always @(posedge clk) begin : b1 automatic logic [0:0] t1_0 = byte'(w0[7:7]); automatic int unsigned t1_1 = g ? (k >>>  10) +  a %  7 :  e[5:2]; automatic logic [7:0] t1_2 = f[d[2:0] +: 1]; begin if ((h ? g +  t1_0	:
 5'b10000? e /* x */ :  k) ^~  ^
      {1{f[8]}}) begin begin case ({a, b}) default: begin t1_1[31:24] =  1'd0
      <<  $unsigned(a) ===  f %  4'sd5; t1_2[6:6] =  f; end 2'd2: begin t1_2[7] =  b ^~  /* x */ (c
&&  e) ^~  (t1_0 !=  d[6:0] &&  t1_0 &  c[3:0]); end 2'd3: begin t1_0 =  g /  1
* 
      b; t1_0 =  {PS, w0, t1_1}; end 2'd3: begin t1_2[7:3] >>= {b, w0, b}&  g ||  d; end endcase end end end t1_2 <<= (b !=  h) *  ((g
      &&  s3) !=  k << 
      3); q1 <= 16'sh2dd ; end
  reg [15:0] m2 [0:7]; always @(posedge clk) begin m2[c[2:0]][7:0] <= {4'((c &&  b) <<< 1)}; q2 <= m2[s3] + e; end
  wire [35:0] w3 = f ? s3[2:0] !=  2'd3 :
 ~ // y + z
  f %  4'sd5;
  assign q3 = e;
endmodule
