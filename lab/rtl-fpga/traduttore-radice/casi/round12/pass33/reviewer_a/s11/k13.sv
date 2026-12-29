module t(input clk, input signed [3:0] a, b, output logic [3:0] y); always_ff @(posedge clk) if (1'($signed(a[1]) / $signed(b[1]))) y <= a; endmodule
