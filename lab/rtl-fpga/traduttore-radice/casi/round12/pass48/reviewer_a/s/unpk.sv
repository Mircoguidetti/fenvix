
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [7:0] m [3:0]; always_ff @(posedge clk) begin m[0] <= a[7:0]; m[3:1] <= m[2:0]; end assign y = {m[3], m[2], m[1], m[0]};
endmodule
