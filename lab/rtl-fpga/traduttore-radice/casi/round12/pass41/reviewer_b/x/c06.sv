module c06(input logic clk, ph, input logic [7:0] d, output logic [7:0] q); logic [7:0] a, b; always_latch if (clk) a = d; always_latch if (!clk) b = a + 8'd1; assign q = b;
endmodule
