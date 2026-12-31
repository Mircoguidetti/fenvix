
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [2:5]; always_ff @(posedge clk) for (int k = $low(m); k <= $high(m); k++) m[k] <= a[7:0] + 8'(k); assign y = $size(m) + m[$left(m)];
endmodule
