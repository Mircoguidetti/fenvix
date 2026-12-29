module t(input logic clk, input logic [3:0] a, b, input logic signed [3:0] s, input logic [7:0] d, output logic [31:0] y); always_ff @(posedge clk) y <= {2{a, {3{b[0]}}, s[3]}} ^ {4{d}}; endmodule
