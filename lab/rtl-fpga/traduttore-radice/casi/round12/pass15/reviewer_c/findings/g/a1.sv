module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
wire h = 1; wire r = h & ~en; always_ff @(posedge clk or negedge r) if (!r) o <= 3; else o <= a; assign o2 = 0;
endmodule
