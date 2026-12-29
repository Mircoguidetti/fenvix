module e4(input clk, input [15:0] d, h, input go, output reg [7:0] n, output reg [15:0] a, b, output reg f);
always @(posedge clk) begin a <= d; b <= h; f <= go; end
wire hit = f & (a[3:0] != b[3:0]);
always @(posedge hit) n <= n + a[7:0];
endmodule
