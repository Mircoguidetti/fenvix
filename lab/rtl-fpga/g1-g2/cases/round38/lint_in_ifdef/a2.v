`ifdef VERILATOR
/* verilator lint_off WIDTH */
`endif
module a2(input clk, input rst, input [3:0] d, output reg [3:0] q);
always @(posedge clk) if (rst) q <= 0; else q <= q + d;
endmodule
