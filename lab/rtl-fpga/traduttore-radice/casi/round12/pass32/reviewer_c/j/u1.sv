module t(input clk, input signed [15:0] a, b, output logic signed [15:0] q); wire signed [31:0] p = a * b; always_ff @(posedge clk) q <= p == 32'sh40000000 ? 16'sh7fff : p[30:15]; endmodule
