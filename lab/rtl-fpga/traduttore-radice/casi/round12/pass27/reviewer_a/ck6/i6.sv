module i6(input clk, c2, rst, input [7:0] d, output logic [7:0] q, r, s); logic [1:0] sel; always_ff @(posedge clk) sel <= d[1:0]; wire ck = sel == 0 ? clk : sel == 1 ? ~clk : sel == 2 ? 1'b0 : 1'b1;
always_ff @(posedge ck) q <= d; always_ff @(posedge c2) r <= q; assign s = r; endmodule
