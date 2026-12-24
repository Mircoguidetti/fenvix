module c1(input logic clk, input logic [7:0] d, output logic [7:0] q);
always @(posedge clk) q <= d;
`ifdef DBG
// verilator public_flat_rw /* @(posedge clk) */
`endif
endmodule
