
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic signed [63:0] p; always_ff @(posedge clk) p <= $signed(a) * $signed(b); assign y = p[63:32];
endmodule
