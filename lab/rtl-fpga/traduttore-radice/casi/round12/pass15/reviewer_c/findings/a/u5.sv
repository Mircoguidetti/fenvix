module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] q, n; logic x; always_ff @(posedge clk) q <= n; always_comb n = q + a; assign o = q; assign o2 = {8{x}};
endmodule
