module r1(input logic clk, input logic [7:0] d, output logic [7:0] q);
logic [7:0] r
`ifdef DBG
/*verilator public_flat_rw @(posedge clk)*/
`endif
;
always @(posedge clk) begin r <= d; q <= r; end endmodule
