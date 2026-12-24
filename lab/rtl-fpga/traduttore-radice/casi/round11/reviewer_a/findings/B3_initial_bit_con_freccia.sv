module nb1(input clk, input w, input [7:0] d, output reg [7:0] q); initial begin q = 8'ha5; q[3:0] <= 4'h7; end always @(posedge clk) if (w) q <= d; endmodule
