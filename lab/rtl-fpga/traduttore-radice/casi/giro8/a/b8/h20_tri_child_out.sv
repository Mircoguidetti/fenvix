module c(input oe, input [3:0] d, output [3:0] p); assign p = oe ? d : 4'bz; endmodule
module h20_tri_child_out(input clk, input oe, input [3:0] d, output reg [3:0] q, r); wire [3:0] p; c u(oe, d, p); always @(posedge clk) begin q <= p + 1; r <= (p === 4'bz) ? 1 : 2; end endmodule
