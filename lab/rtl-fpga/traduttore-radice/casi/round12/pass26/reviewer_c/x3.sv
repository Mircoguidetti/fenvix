module x3(input clk, rst_n, input [7:0] a, b, output logic [7:0] q, r, s);
logic r1, r2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1};
always_ff @(posedge clk or negedge r2) if (!r2) q <= 8'haa; else q <= q + a;
always_ff @(posedge clk) if (!r2) r <= 0; else r <= r + b; assign s = {r1, r2, 6'b0};
endmodule
