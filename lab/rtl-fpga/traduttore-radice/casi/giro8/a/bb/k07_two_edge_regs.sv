module k07_two_edge_regs(input clk, input [3:0] d, output reg [3:0] q, r); always @(posedge clk) begin q <= d; end always @(negedge clk) begin r <= q; end endmodule
