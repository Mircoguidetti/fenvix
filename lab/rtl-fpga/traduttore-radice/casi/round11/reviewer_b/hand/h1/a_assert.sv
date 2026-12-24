//C clk=2
module a_assert(input clk, input [3:0] d, output reg [7:0] err, output reg [3:0] q);
 initial err = 0;
 always @(posedge clk) begin q <= d; assert (d != 4'd9) else err <= err + 1; end
endmodule
