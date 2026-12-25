module k_two_same(input clk, clk2, input [7:0] d, output logic [7:0] a, b, c); always_ff @(posedge clk) a <= d + c; always_ff @(posedge clk2) b <= a; always_ff @(negedge clk2) c <= b ^ a; endmodule
