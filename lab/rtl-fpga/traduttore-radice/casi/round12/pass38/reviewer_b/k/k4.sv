module k4(input clk, input rst, input [7:0] d, input v, output logic [7:0] q, output logic r);
logic r1, r2; always_ff @(posedge clk or posedge rst) if (rst) {r2, r1} <= 2'b11; else {r2, r1} <= {r1, 1'b0}; assign r = r2; always_ff @(posedge clk or posedge r2) if (r2) q <= 8'h5a; else if (v) q <= d - q;
endmodule
