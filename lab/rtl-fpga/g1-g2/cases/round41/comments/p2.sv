module p2(input logic clk, input logic [7:0] d, output logic [7:0] q);
always @(posedge clk) q <= d;
`ifdef DBG
// verilator lint_off WIDTH /* checked by hand */
`endif
endmodule
