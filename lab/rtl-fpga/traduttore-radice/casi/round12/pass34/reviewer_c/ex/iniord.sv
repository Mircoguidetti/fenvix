module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] p; initial begin p = 3; q = p + 1; p = 5; end always @(posedge clk) begin q <= p; p <= a; end assign w=p;
endmodule
