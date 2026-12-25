module sn_iff_two(input clk, input e, f, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or posedge clk iff f) q <= q + d; endmodule
