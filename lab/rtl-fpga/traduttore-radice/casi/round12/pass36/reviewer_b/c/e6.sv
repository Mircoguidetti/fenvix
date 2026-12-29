module e6(input clk, input en, input [15:0] d, h, output reg [7:0] n, output reg [31:0] a, b);
always @(posedge clk) if (en) begin a <= a + d*h; b <= {b[15:0], d ^ h}; end
wire hit = &(a ^ {b[7:0], b[31:8]});
always @(posedge clk or posedge hit) if (hit) n <= n + 3; else n <= n - 1;
endmodule
