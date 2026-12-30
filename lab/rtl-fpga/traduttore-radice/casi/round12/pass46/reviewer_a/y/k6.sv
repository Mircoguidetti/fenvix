module k6(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic t; always_ff @(posedge clk) if (en) t <= ~t; logic r1, r2, r3; always_ff @(posedge clk2) {r3, r2, r1} <= {r2, r1, t}; always_ff @(posedge clk2) if (r3 ^ r2) q <= {a, b}; assign o = {r1, r2, r3, t};
endmodule
