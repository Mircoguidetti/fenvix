module t(input clk, input [63:0] a, b, input uns, input [7:0] d, output logic [7:0] y); wire [64:0] s = {1'b0,a} - {1'b0,b}; wire lt = s[64] ^ uns; always_ff @(posedge clk) if (lt) y <= d; endmodule
