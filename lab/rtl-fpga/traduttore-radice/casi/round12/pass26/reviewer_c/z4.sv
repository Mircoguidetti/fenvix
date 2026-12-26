module z4(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
wire [7:0] t; assign t[3:0] = a[3:0]; assign t[7:4] = t[3:0] + b[3:0]; logic [7:0] u; always_comb begin u[0] = t[7]; for (int i = 1; i < 8; i++) u[i] = u[i-1] ^ t[i]; end always_ff @(posedge clk) q <= u; assign r = u; assign s = q ^ t;
endmodule
