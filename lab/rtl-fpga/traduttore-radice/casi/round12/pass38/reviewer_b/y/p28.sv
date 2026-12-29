module p28(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [7:0] cn; always_ff @(posedge clk) if (rst) cn = 0; else if (cn == 99) cn = 0; else cn = cn + 1; always_ff @(posedge clk) if (cn == 5) q <= a; assign r = 32'(x) * y == 32'h9c41;
endmodule
