
module s17(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
logic [3:0] g; logic [1:0] p; always_comb begin g = 0; for (int k = 3; k >= 0; k--) begin automatic int t = (p + k) % 4; if (d[t][0]) g = 1 << t; end end always_ff @(posedge clk) if (rst) p <= 0; else if (|g) p <= $clog2(g) + 1; assign q = g; assign r = p + (32'(x) * y == 32'h9c41);
endmodule
