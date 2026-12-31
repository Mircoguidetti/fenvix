
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
integer k; reg [31:0] r; always @(posedge clk) begin for (k = 0; k < 32; k = k + 1) r[k] <= a[31 - k]; y <= r; end
endmodule
