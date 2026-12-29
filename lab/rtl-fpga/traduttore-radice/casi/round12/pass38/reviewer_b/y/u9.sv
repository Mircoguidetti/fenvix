
module u9(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [3:0] c; wire tc = c == 9; always_ff @(posedge clk or posedge tc) if (tc) c <= 0; else c <= c + 1; assign q = c; always_ff @(posedge clk) r <= 32'(x) * y == 32'h9c41 ? r + c : r;
endmodule
