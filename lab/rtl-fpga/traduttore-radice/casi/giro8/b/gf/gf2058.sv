module gf2058_c1 #(parameter N = 6, parameter signed [5:0] K = -3) (input clk, input signed [7:0] x, input signed [19:0] y, output reg [15:0] z, output [19:0] v);
  always @(posedge clk) z <= {x, y} >> N; assign v = y - x;
endmodule
module gf2058(input clk, input rst_n, input a, b, input [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [15:0] g, input [31:0] h, input signed [2:0] s3, input [39:0] k, output reg [3:0] q0, output [35:0] q1, output reg [7:0] q2, output [32:0] q3);
  localparam [4:0] PU = 21; localparam signed [3:0] PS = -3; localparam PI = -7; localparam PN = 8'd200; typedef logic signed [4:0] t5;
  always @(negedge clk) q0 <= d;
  wire [15:0] z1; wire [19:0] v1; assign q1 = {z1, v1};
  gf2058_c1 #(25) u1 (.clk(clk), .x(s3 <<  5), .y(f -  (a ||  d)), .v(v1), .z(z1));
  reg signed [47:0] r2; always @(posedge clk or negedge rst_n) if (~rst_n) r2 <= 37; else begin if (a) begin r2 <=  f // y + z
  %  /* x */ 4'sd5; begin if ($unsigned(e) &&  k) begin case (s3) -2: begin r2[47:33] <=  (g >>>  b) /  7; end default ; endcase r2 <=  unsigned'($unsigned(f[6:6])); end end end end
  always @(posedge clk) q2 <= r2;
  wire [2:0] w3 = {2'(a), PU};
  assign q3 = a >  {PS, 11'(15), g};
endmodule
