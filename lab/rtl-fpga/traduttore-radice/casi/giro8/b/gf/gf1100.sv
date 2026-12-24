module gf1100(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg signed [31:0] q1, output reg [63:0] q2, output reg [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [31:0] r0; always @(posedge clk or negedge rst_n) if (~rst_n) r0 <= PS; else r0 <=  g &&  e;
  always @(posedge clk) q0 <= r0;
  reg signed [3:0] m1 [0:7]; always @(posedge clk) begin m1[g[10:8]] <= 9'sh18; q1 <= m1[c[2:0]] >>> 1; end
  reg [6:0] r2;
  always @(posedge clk) begin r2 <=	 $unsigned(!	r0); q2 <= r2 ^ d; end
  always @(posedge clk) begin : b3 automatic logic [7:0] t3_0 = a; automatic bit signed [9:0] t3_1 = (r0 |  s3) *  g
== 
(r2 &  | r2); t3_1[7:7] <<= (g >  a) <<<  4 ==  (e[3:2] ===  b); begin if ($signed((b |  r0) <  32'sh70bc9378)) begin case (d[7:5]) 4'd14, 2: begin t3_0 =  {s3, k}; t3_1 *= (t3_0 // y + z
  ? c :  g[12]) >=  (t3_0[s3] &&  c) & 	r0; end 2: begin t3_0[0:0] =  (8'd7 /* x */ ? ^ a :  k[12] <=  t3_0) |  ~^ a *  r0; end default: begin t3_1 =  (b <<  h[12]) +  t3_1 +  (10+  (h -  s3)); t3_0 =  a >=  e  *  t3_1[6:5] !=  b; end endcase t3_0[d[1:0] +: 2] =  b; end end casex ({a, b}) 2'd1: begin t3_0 =  | $signed(f[6:4]) &  (a ~^  d |  k ===  /* x */ r0); begin if (b |  f >  {a}) begin t3_0 =  ! r0; end end end 2'b11: begin begin if ({1{PU}}) begin t3_0[c[1:0] +: 4] <<= & t3_1 ? - g /* x */ : // y + z
   h &&  t3_1; t3_1 =  (r2  >=  7 &&  4 <=  r0) !=  a; end end end 2'bx0: begin t3_0[6:4] =  a %  4'sd5  == 
      16'b10101010011001; t3_0 =  $unsigned(~| 2'd3 ^  c); end default: begin begin t3_1 =  t3_0[4:4]; end t3_0 =  (r2 === 5'd19) <  20'(e[s3 +: 2] >=  r2[6:6]); end endcase q3 <= (a >>>  3) %  2 || signed'(e[6] *  k[29:21]) ; end
endmodule
