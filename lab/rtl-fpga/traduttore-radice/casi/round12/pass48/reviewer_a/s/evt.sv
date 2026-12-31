
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [3:0] c; always @(posedge clk) begin c = c + 1; if (c == 3) c = 0; y <= c; end
endmodule
