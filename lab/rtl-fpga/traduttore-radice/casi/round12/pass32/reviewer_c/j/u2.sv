module t(input clk, input signed [15:0] a, b, output logic sat); wire signed [31:0] p = a * b; always_ff @(posedge clk) sat <= p > 32'sh3fffffff; endmodule
