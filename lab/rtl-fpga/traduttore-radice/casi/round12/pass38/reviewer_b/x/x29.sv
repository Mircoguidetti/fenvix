
module x29(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
logic [31:0] t; always_ff @(posedge clk) {t[31:16], t[15:0]} <= {t[15:0], a, b}; assign {q, r} = {t, a};
endmodule
