module gf1194(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [31:0] q0, output reg [0:0] q1, output reg [63:0] q2, output [3:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  reg [2:0] r0 = 1;
  always @(posedge clk) begin begin r0 <=  e +  k <<<  (b ? s3 :  f[5]) <=  $unsigned(f); r0 <=  ^ ((8'd40 &  /* x */ b) /* x */ %  7); r0[2:2] <= /* x */  'h77 ^~  a; end q0 <= r0 + 1; end
  int r1;
  always @(posedge clk) begin begin if (f[7:5]) begin r1 <=  c; r1 <=  c ===  (h[a +: 3]
      ^~  18 ? g :  s3); end else begin r1[19:14] <=  s3 !=  g ^~  a ==  a >=  e; end end q1 <= r1 + 1; end
  reg [47:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 0; else r2 <=  {f, d, h} ^  $signed(e);
  always @(posedge clk) q2 <= r2;
  wire [7:0] w3 = ! (h <  g);
  assign q3 = 0;
endmodule
