
module s11(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] t1, t2; always_latch if (clk) t1 = a; always_latch if (!clk) t2 = t1; always_ff @(posedge clk) begin q <= t2; r <= 32'(x) * y == 32'h9c41 ? r + t1 : r; end
endmodule
