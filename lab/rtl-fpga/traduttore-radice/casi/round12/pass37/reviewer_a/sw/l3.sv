module l3(input logic clk, input logic en, input logic [7:0] d, output logic [7:0] q); logic [7:0] m,s; always_latch if (!clk) m = d; always_latch if (clk) s = m; assign q=en?s:8'd0; endmodule
