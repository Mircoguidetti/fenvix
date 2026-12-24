module i02_initial_both(input clk, input e, input [3:0] a, output reg [3:0] q); initial begin q <= 4'd5; q = 4'd2; end always @(posedge clk) if (e) q <= a; endmodule
