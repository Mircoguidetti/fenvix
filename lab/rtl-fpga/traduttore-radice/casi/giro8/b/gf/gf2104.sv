module gf2104(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [0:0] q0, output reg [32:0] q1, output reg signed [0:0] q2, output reg signed [63:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire signed [7:0] w0 = ~^ h ~^  g;
  assign q0 = 3'd5 ^~  t5'(h ^ 	d);
  bit [5:0] w1; always_comb begin w1 = f <<  f[9:8] ? g :  (s3 ? b:  f[12:5]) >>  ~| a; w1 |= w1 <<  8'sh99 <<  /* x */ 8	<< 
      1; end
  always @(posedge clk) q1 <= w1;
  always @(negedge clk) q2 <= e ===  w1 -  ('h3 &&  b);
  reg signed [11:0] r3;
  always @(posedge clk) begin r3[11:9] <=  ((b <  33'b110101000101010011000110110011110) <<< 1) %  2; q3 <= r3 + 1; end
endmodule
