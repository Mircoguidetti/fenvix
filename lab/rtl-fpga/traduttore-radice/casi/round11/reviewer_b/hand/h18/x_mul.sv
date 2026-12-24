//C clk=2
module x_mul(input clk, input [63:0] a, b, output reg [127:0] p); integer i; reg [127:0] s; always @* begin s = 0; for (i = 0; i < 64; i = i + 1) if (b[i]) s = s + ({64'd0, a} << i); end always @(posedge clk) p <= s; endmodule
