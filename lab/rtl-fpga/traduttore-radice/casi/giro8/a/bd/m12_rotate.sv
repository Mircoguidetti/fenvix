module m12_rotate(input clk, input [7:0] a, input [2:0] n, output reg [7:0] q, r); wire [15:0] d = {a, a} >> n; always @(posedge clk) begin q <= d[7:0]; r <= (a << n) | (a >> (8 - n)); end endmodule
