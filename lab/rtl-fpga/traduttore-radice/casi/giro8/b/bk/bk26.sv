module bk26(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [0:0] q0_0, output reg [32:0] q0_1, output reg [12:0] q1_0, output reg [12:0] q1_1, output reg [7:0] q2_0, output reg [7:0] q2_1);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  logic [30:0] x0_0 = 0;
  reg [0:0] x0_1 = 0;
  logic [31:0] x0_2 = 0;
  always @(posedge clk) begin x0_2 |= int'(c[0]); q0_0 <= unsigned'(h) ? ~ x0_1 :  c; q0_1 <= x0_2; x0_0[15:8] =  x0_1 ==  {x0_0}; end
  reg signed [47:0] x1_0;
  bit [5:0] x1_1 = 1;
  always @(posedge clk) begin q1_1 <= x1_1; begin x1_1 =  | a; end q1_0 <= {2'(3'd5)} ^  a; x1_1[5:4] =  g %  4'sd5 <<<  1 <=  g; end
  logic signed [2:0] x2_0 = 0;
  logic [32:0] x2_1;
  reg signed [47:0] x2_2;
  always @(posedge clk) begin x2_2 =  x2_1; x2_1 =  a <<<  8 <<  9 ? c :  s3; q2_0 <= g; begin x2_2 =  x2_2; x2_0 >>= (x2_1[d[2:0] +: 4] ||  f) %  7; x2_0 =  x2_2 %  7; end x2_0 =  PI; q2_1 <= x2_2; end
endmodule
