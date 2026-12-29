module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
typedef logic [3:0] T [2]; logic [3:0] i, j; T z; always @(posedge clk) begin '{i, j} = z; z = '{a, b}; q <= {i,j}; end assign w=0;
endmodule
