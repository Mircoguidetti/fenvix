module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] q; logic v; assign o = q & {8{v}}; always_ff @(posedge clk) q <= a; assign o2 = 0;
endmodule
