module c35_reg_arr_const_idx(input clk, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:3]; always @(posedge clk) begin m[0] <= d; m[1] <= m[0]; m[2] <= m[1] + 1; m[3] <= m[2] ^ m[0]; q <= m[3]; end
endmodule
