module t(input clk, input en, input [7:0] x, output [7:0] z);
reg [7:0] a, b; wire [7:0] m = a + 1; 
always @(posedge clk) begin a <= x; if (en) b <= m; end
assign z = b;
endmodule
