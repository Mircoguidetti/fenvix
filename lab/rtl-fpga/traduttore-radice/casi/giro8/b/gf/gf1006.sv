module gf1006(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output [31:0] q1, output reg [7:0] q2, output [12:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= c;
  wire [19:0] w1 = (s3[2:2] ? s3 /* x */ %  /* x */ 5'd9 :
       a >  g[c]) &&  10;
  assign q1 = ('h33819e61 <<  9) /  3 ? k[13:3] :  h !=  d[s3 +: 1] ||  | 32'shdac6ab8b;
  reg [7:0] m2 [0:7]; always @(posedge clk) begin if (~^ (12 !=  // y + z
  5'sh1f) ==  (a ==  g ^  g)) m2[s3] <= s3 <<<  4; q2 <= m2[h[2:0]] * d; end
  wire signed [7:0] w3 = a ? (w1[8] ==  1) <<<  3 : a &  {h, 1'(e), PS};
  assign q3 = k +  f ? f :  ~| {6'(s3)};
endmodule
