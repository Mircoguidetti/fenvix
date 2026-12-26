module l5(input clk, we, input [7:0] a, b, output logic [7:0] q, r, s);
logic set, rst, z; assign set = a[0] & ~a[1], rst = a[1] & ~a[0]; always_latch if (set) z = 1; else if (rst) z = 0;
always_ff @(posedge z) q <= q + 1; always_ff @(posedge clk iff z) r <= r + 1; always_comb s = {7'b0, z};
endmodule
