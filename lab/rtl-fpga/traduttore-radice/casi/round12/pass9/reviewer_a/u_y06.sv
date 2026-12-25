module t(input clk, input [95:0] a, b, input uns, input [7:0] d, output logic [7:0] y); wire [96:0] s = {1'b0,a} - {1'b0,b}; always_ff @(posedge clk) if (s[96] != uns) y <= d; endmodule
