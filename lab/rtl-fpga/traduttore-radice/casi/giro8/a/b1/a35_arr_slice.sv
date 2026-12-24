module a35_arr_slice(input clk, input [3:0] a, input [1:0] i, output reg [3:0] q);
reg [3:0] m [0:3]; always @(posedge clk) begin m[0] <= a; m[1:3] <= m[0:2]; q <= m[i]; end
endmodule
