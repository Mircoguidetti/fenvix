module s(input clk, output [3:0] q, output [3:0] r); assign q = {4{clk}}; endmodule
module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); wire [3:0] a, b; s u(clk, a, b); always_ff @(posedge clk) y <= b; assign z = a; endmodule
