module t(input clk, input d, output logic q, r); initial begin q <= 1; r = q; end always @(posedge clk) q <= d; endmodule
