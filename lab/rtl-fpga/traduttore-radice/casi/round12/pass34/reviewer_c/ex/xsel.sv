module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
assign w = a[3:0] >> b; always @(posedge clk) begin q <= {a,b} >> a[1:0] << b[1:0]; end
endmodule
