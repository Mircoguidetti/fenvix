module sx(input [3:0] i); wire [3:0] y = i + 1; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
sx u(a); reg [3:0] z; always @* z = u.y + b; assign w=z;
endmodule
