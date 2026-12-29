
module x6(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
parameter int T [4] = '{1, 3, 5, 7}; always_ff @(posedge clk) begin q <= a * T[i]; r <= T[j] + T[3 - i]; end
endmodule
