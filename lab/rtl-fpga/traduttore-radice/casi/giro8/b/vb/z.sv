module z(input clk, input a, input d, output reg q); wire x = a ? d : 1'bz; always @(posedge clk) q <= x === 1'bz; endmodule
