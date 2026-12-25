module gb2(input clk, input [7:0] a, output logic [7:0] y, z, w);
 logic [7:0] q = 8'h5a, r; logic [3:0] i0; initial begin i0 = 3; for (int k = 0; k < 8; k++) r[k] = k[0]; end wire [7:0] x = q ^ r; assign y = x; always_ff @(posedge clk) begin q <= {q[6:0], x[7]}; r <= r + i0; i0 <= i0 + 1; end assign z = {2{i0}}; always_ff @(posedge clk) w = w + a;
endmodule
