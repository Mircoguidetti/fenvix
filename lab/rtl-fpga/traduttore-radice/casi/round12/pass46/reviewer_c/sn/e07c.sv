module e07c(input clk, tck, tms, se, input [3:0] si, input [7:0] d, output logic [7:0] q, output logic so); // scan chain with a muxed clock and shift
wire ck = se ? tck : clk; always_ff @(posedge ck) if (tms) q <= {q[6:0], si[0]}; else q <= d; always_ff @(negedge ck) so <= q[7]; endmodule
