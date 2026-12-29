module f2(input clk, input clk2, input [3:0] d, output logic [3:0] q, r, output x); always_ff @(posedge clk) q <= d; always_ff @(posedge clk2) r <= d; assign x = clk & clk2;
endmodule
