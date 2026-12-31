
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] m [1 << 14]; always_ff @(posedge clk) begin if (en) m[a[13:0]] <= b; y <= m[b[13:0]]; end
endmodule
