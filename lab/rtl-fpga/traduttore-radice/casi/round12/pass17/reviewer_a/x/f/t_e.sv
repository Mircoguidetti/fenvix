module t_e(input clk, input [5:0] a, input [1:0] q, r, input [7:0] d, output logic [31:0] o);always_ff @(posedge clk) o[(a << 5) + (q << 3) + {r, 1'b0} +: 2] <= d[1:0]; endmodule
