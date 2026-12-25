module os_dly_mixed(input clk, input [7:0] a, output logic [7:0] q, r); always @(posedge clk) q <= #1 a; always @(posedge clk) r <= q; endmodule
