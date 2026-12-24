module k08_xnor_forms(input clk, input [3:0] a, b, output reg [3:0] q, output reg [3:0] r); always @(posedge clk) begin q <= a ~^ b; r <= {a ^~ b} ^ {3'd0, ~^a}; end endmodule
