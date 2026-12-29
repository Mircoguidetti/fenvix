module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] p; always @(posedge clk) begin p = a; p[3:0] = p[3:0] + b; q = p << 1; q[0] = p[3]; end assign w=p;
endmodule
