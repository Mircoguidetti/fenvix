module k13_always_ff_iff(input clk, input e, input [7:0] d, output reg [7:0] q); always_ff @(posedge clk iff e) q <= d; endmodule
