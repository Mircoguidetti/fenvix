module p13(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] c; always_ff @(posedge clk) if (rst) c <= 0; else c += a; always_ff @(posedge clk) if (rst) r <= 0; else if (32'(x) * y == 32'h9c41) r -= 3; else r <= r ^ c; assign q = c;
endmodule
