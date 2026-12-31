
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [31:0] m [256]; initial begin for (int k = 0; k < 256; k++) m[k] = 0; end always_ff @(posedge clk) begin if (en) m[a[7:0]] <= b; y <= m[b[7:0]]; end
endmodule
