module p11(input clk, input [7:0] a, input [2:0] n, output logic [7:0] rl, rr, output logic [15:0] m); // rotates and masks
always_ff @(posedge clk) begin rl <= (a << n) | (a >> (8 - n)); rr <= {a, a} >> n; m <= (16'hffff >> (16 - 2 * n)) << a[3:0]; end endmodule
