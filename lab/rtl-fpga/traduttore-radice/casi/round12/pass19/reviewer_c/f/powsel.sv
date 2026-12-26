module t(input clk, input signed [3:0] x, input [7:0] u, output reg [15:0] q, output reg [7:0] r, output s);
reg [255:0] m;
always @(posedge clk) begin q <= u * (x ** 2); r <= {u} > (x**3) ? 1 : 2; end
assign s = (x**2) == u;
endmodule
