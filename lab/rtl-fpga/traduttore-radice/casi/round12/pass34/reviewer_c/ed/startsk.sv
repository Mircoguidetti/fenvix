module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] z; task g; z = b; endtask always @* begin g; q = a + z; end
endmodule
