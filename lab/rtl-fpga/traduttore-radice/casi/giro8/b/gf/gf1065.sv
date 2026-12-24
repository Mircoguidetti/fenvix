module gf1065(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0, output reg [3:0] q1, output reg [0:0] q2, output [0:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(posedge clk) begin : b0 automatic logic [6:0] t0_0 = byte'(g); automatic logic [6:0] t0_1 = a; automatic logic signed [47:0] t0_2 = 2'd1 ==  k; begin t0_0 =  ((a
? g[14:6] :   16'sh320c) <=  t0_1) >> 8; t0_2[11] =  ~^ 9'sh29; end t0_0[4:1] =  d[c[2:0]] ^  k <  b; case (c) -2: begin t0_2 &= 16'sh6710 +  (d - 	c) -  /* x */ t0_1; end -3: begin t0_2[24] =  (k !=  t0_0[5:2]) >>  9; t0_1 =  ! ((a &  k) <  g); end default: begin begin if (c >>>  ^ t0_1) begin case (c) default ; 5'd27, 0: begin t0_1 =  int'(a // y + z
  <<<  0); end 5'd9, 3: begin t0_2 |= & (7 ~^  '0); end endcase begin if (k) begin t0_1 ^= {g, k} &  {2{PU}}; end else begin t0_2[27:27] =  t0_1 ? {t0_2}	:  k /* x */ ? t5'(g) :  d; end end end else begin begin if (a * 
      c // y + z
  ? (f ^  b) == 
s3[2:1]
      :  k == 33'd6254298887) begin t0_2[30:28] =  g >> 	2; t0_2 >>>= $unsigned(t0_1) !=  ('0 ||  a <  t0_2); end else begin t0_1 =  ((f ? t0_2[a +: 2] : // y + z
   a) |  k[35:34]) ===  (t0_2 >>  d  ^  // y + z
  a); end end end end t0_1 =  s3; end endcase t0_2 =
 (h[g[4:0]] - 	2'sh3 ? t0_2[28] /* x */ :  4'd0) %  4'sd5; q0 <= $unsigned($signed(h))
      >>>  5 ; end
  reg [15:0] m1 [0:7]; always @(posedge clk) begin m1[d[2:0]] <= {e[6:3], 2'('h580961f3), 5'(PI ==  e[6:6] -  e)}; q1 <= m1[h[2:0]] ; end
  always @(negedge clk) q2 <= c;
  wire signed [7:0] w3 = d;
  assign q3 = s3;
endmodule
