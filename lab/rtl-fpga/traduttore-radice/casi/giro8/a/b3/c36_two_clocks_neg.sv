module c36_two_clocks_neg(input clk, input [7:0] d, output reg [7:0] q); reg [7:0] t, u; always @(negedge clk) t <= d; always @(posedge clk) begin u <= t; q <= u ^ t; end
endmodule
