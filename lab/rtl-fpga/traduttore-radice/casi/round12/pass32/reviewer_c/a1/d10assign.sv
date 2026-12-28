module t(input clk, input d, output logic o, p); logic w = 1'b1; assign w = d; logic r = w; initial p = w; always_latch if (clk) o = r; endmodule
