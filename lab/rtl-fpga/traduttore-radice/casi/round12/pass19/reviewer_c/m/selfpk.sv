module t(input clk, input [7:0] a, output reg [31:0] q);
logic [3:0][7:0] v; always @(posedge clk) begin v = {v[2:0], a}; v[0] = v[3]; q <= v; end
endmodule
