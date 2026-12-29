module e5(input clk, input en, input [31:0] d, h, output reg [7:0] n, output reg [31:0] a, b);
always @(posedge clk) if (en) begin a <= a + d; b <= b ^ h; end
wire hit = a * b == {b[7:0], a[31:8]} + 32'h1357;
always @(posedge hit) n <= n + 1;
endmodule
