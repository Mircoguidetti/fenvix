module gf2071(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg signed [12:0] q0, output reg signed [3:0] q1, output reg [63:0] q2, output reg [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  function automatic signed [7:0] f0(input signed [7:0] x, input signed [7:0] y); reg signed [8:0] t; t = | $unsigned(k ^  e); t[1] |= d[7:7] *  {6'(^ a), 1'(5'shc), 10'(h)}; f0 = + b ^ 
(c[3:3] ? h :  c[1:0]) &  /* x */ (y ? s3 :  e); endfunction
  reg [3:0] m0 [0:7]; always @(posedge clk) begin m0[d[2:0]][1:0] <= (PI &   (f ? a :  c)) ==  g; q0 <= m0[h[2:0]] * d; end
  always @(negedge clk) q1 <= {f, g} ==  e <<< 
      (g[9:7]
      ||  c);
  reg signed [15:0] m2 [0:7]; always @(posedge clk) begin m2[s3][7:0] <= 5'sh11; q2 <= m2[c[2:0]] + e; end
  always @(posedge clk) begin : b3 automatic int t3_0 = 1; begin begin if ((h[25] ===  a /  /* x */ 4) %  5) begin begin if (f <  /* x */ (16'd46204 ? k &  5'b1000 :  e)) begin t3_0[c[1:0] +: 3] &= (h
      &&  a >>  8)	+  ((h <<  5) +  s3[2]); end end end end end t3_0 =  t3_0[17:6]; q3 <= k ; end
endmodule
