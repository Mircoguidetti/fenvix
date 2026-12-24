module i03_initial_delay(input clk, input e, input [3:0] a, output reg [3:0] q); initial begin q = 1; #5 q = 4'd9; end always @(posedge clk) if (e) q <= a; endmodule
