module h12(input clk, en, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x, y; always @(posedge clk) x = a; always @(posedge en) y = x + 1; always @(posedge clk) q <= y; assign r = x ^ y; always @(negedge clk) s = y;
endmodule
