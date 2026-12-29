module t(input clk, input [3:0] d, output logic [4:0] o); logic [3:0] a; logic c; always_ff @(posedge clk) {c, a} <= a + d + c; assign o = {c,a}; endmodule
