module a6(input clk, input [2:0] i, n, input [15:0] d, output y, output logic [1:16] q);
 wire [0:15] v = d; assign y = v[i + n];
 always_ff @(posedge clk) q[i + n + 3'd1] <= d[0];
endmodule
