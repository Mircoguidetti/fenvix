module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic q = 1; always_comb begin q = en; end logic [7:0] k; wire w = q; always_ff @(negedge w or posedge clk) if (!w) k <= 8'haa; else k <= k + 1; assign o = k; assign o2 = 0;
endmodule
