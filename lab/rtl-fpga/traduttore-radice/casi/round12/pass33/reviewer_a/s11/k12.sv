module t(input clk, input signed [3:0] a, b, output logic y); wire signed q = a[0:0] / b[0:0]; always_ff @(posedge clk) y <= q ? y : ~y; endmodule
