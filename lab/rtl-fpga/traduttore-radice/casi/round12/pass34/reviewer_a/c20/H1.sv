module t(input clk, en, input d, output o, output logic q); logic x [0:1]; always_comb x[0] = en ^ q; always_latch if (x[0]) x[1] = d; assign o = x[1]; always_ff @(posedge clk) q <= d; endmodule
