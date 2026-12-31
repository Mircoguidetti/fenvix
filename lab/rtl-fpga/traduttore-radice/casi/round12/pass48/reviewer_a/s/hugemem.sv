
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] m [1 << 18]; always_ff @(posedge clk) begin if (en) m[a[17:0]] <= b; y <= m[b[17:0]]; end
endmodule
