module b(input i, output o); assign o = ~i; endmodule
module t(input clk, input [3:0] d, output logic [3:0] y); wire [4:0] c; assign c[0] = clk; b u[3:0](c[3:0], c[4:1]); always_ff @(posedge c[4]) y <= d; endmodule
