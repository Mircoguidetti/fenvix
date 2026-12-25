module sn_iff_and_plain(input clk, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or posedge clk) q <= q + d; endmodule
