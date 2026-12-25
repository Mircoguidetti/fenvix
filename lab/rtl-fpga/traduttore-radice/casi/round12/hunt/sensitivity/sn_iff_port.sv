module snp(input c1, c2, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge c1 iff e or posedge c2) q <= q + d; endmodule
module sn_iff_port(input clk, input e, input [7:0] d, output [7:0] q); snp u(clk, clk, e, d, q); endmodule
