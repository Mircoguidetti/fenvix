module d20_type_op(input clk, input signed [3:0] a, input [7:0] b, output reg [15:0] q); always @(posedge clk) begin automatic type(a) t = b; q <= t + type(b)'(a) + $bits(type(a)); end
endmodule
