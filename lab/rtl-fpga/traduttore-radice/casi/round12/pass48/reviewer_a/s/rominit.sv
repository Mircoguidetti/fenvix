
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [15:0] m [256]; initial for (int k = 0; k < 256; k++) m[k] = 16'(k * k); always_ff @(posedge clk) y <= {m[a[7:0]], m[b[7:0]]};
endmodule
