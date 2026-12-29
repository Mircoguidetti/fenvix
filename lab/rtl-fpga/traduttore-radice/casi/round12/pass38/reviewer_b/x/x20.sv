
module x20(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
always_ff @(posedge clk) begin q <= $signed(a) / 3; r <= $signed({a, b}) % $signed(b | 1); end
endmodule
