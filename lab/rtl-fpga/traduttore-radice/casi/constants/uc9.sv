module uc9(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
reg [7:0] m [0:(('1 > 3) ? 7 : 3)]; always @(posedge clk) begin m[d[2:0]] <= e; q <= m[d[5:3]]; end
endmodule
