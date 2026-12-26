module f7(input clk, c2, input [7:0] d, output logic [7:0] q, r); always @(posedge clk iff c2) q = q; assign r = q; endmodule
