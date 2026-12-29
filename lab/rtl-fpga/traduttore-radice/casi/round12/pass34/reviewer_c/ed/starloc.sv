module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] z; always @* begin : bb reg [3:0] l; l = a + 1; z = l + b; end assign w=z;
endmodule
