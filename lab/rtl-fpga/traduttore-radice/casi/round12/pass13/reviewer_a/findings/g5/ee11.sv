module ee11(input clk, input [7:0] a, output logic [7:0] y, output logic [7:0] w); logic [7:0] m [0:3]; wire r = 1; initial begin m[0] = 1; m[1] = 2; m[2] = 3; m[3] = 4; end
 always @(posedge clk or posedge r) if (r) m[0] <= 9; else m[1] <= a; always_ff @(posedge clk) y <= m[a[1:0]] + a; assign w = m[0]; endmodule
