module gf1132_c3 #(parameter N = 1, parameter signed [5:0] K = -5) (input clk, input signed [32:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf1132(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output [63:0] q0, output reg [32:0] q1, output reg [31:0] q2, output [35:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  wire [7:0] w0 = f * (e
>>  0);
  assign q0 = ~| (+ (^ d[2]));
  reg [3:0] r1 = 1;
  always @(posedge clk) begin r1[3:3] <=	 (h *  f ~^  - '1) >>  0; q1 <= r1 + 1; end
  reg signed [47:0] r2;
  always @(posedge clk) begin begin begin if ((h &  $unsigned(PI)) +  (! k ? b
? c[c[1:0]]
:  w0 :  g[14:4])) begin r2 <=  r1; end else begin begin if (r1[2:0] <  a |  h) begin r2 <=  ~& (c %  7); r2 <=  f; end else begin r2 <=  $unsigned(+ (e ? 32'd1890447547 :  f[11:11])); r2[28] <=  ~^ a; end end end end r2[44:26] <=  w0[4:3] ^  {c, f[11], e}; end q2 <= r2 ^ d; end
  wire [15:0] z3; wire [19:0] v3; assign q3 = {z3, v3};
  gf1132_c3 #(16) u3 (clk, (b ||  32'b11011010110010111110000000110) *  ~| 'h6 ==  k[26:13], $unsigned(& s3[2:2]), z3, v3);
endmodule
