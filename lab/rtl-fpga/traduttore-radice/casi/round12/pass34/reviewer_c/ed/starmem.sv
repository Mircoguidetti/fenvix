module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] m[0:3]; reg [3:0] z; always @(posedge clk) m[b[1:0]] <= a; always @* z = m[a[1:0]]; assign w=z;
endmodule
