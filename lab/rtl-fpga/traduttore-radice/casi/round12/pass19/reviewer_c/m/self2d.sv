module t(input clk, input [7:0] a, output reg [7:0] q);
logic [7:0] v [2][2];
always @(posedge clk) begin v[0] = '{a, v[1][0]}; v[1] = v[0]; v = '{v[1], v[0]}; q <= v[1][1]; end
endmodule
