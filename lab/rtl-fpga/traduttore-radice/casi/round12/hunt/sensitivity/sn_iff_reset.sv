module sn_iff_reset(input clk, rst_n, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or negedge rst_n) if (!rst_n) q <= 1; else q <= q + d; endmodule
