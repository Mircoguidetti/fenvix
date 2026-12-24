module c(input oe, input [3:0] d, inout [3:0] p); assign p = oe ? d : 4'bz; endmodule
module b35_tri_child(input clk, input oe, input [3:0] d, input [3:0] e, output reg [3:0] q);
wire [3:0] p; c u(oe, d, p); c v(~oe, e, p); always @(posedge clk) q <= p;
endmodule
