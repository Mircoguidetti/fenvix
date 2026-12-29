module x_q #(parameter W = 1, D = 2)(input clk, input [W-1:0] d, output [W-1:0] o); logic [D-1:0][W-1:0] s; always_ff @(posedge clk) s <= {s[D-2:0], d}; assign o = s[D-1]; endmodule
module x18(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
x_q #(8, 4) u [3:0] (.clk, .d(v), .o(r)); assign q = 0;
endmodule
