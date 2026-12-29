module e3(input clk, input [15:0] d, h, output reg [7:0] n, output reg [15:0] a, b);
always @(posedge clk) begin a <= d; b <= h; end
wire hit = a == b;
always @(posedge clk or posedge hit) if (hit) n <= 0; else n <= n + 1;
endmodule
