
module x32(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [2:0] g; assign g = {a > b, a == b, a < b}; always_comb priority casez (g) 3'b1??: q = 1; 3'b?1?: q = 2; default: q = 3; endcase assign r = $onehot(g) + $isunknown(a) + $bits(g);
endmodule
