module k_clk_out(input clk, input en, output o, output g, output logic q); assign o = ~clk; assign g = clk & en; always_ff @(posedge clk) q <= en; endmodule
