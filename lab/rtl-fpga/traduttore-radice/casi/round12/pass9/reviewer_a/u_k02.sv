module t(input clk, input [63:0] a, b, input cin, sub, input [7:0] d, output logic [7:0] y, output logic [63:0] r, output logic cf);
 wire [64:0] s = sub ? {1'b0,a} - {1'b0,b} - 65'(cin) : {1'b0,a} + {1'b0,b} + 65'(cin);
 always_ff @(posedge clk) begin r <= s[63:0]; cf <= s[64] ^ sub; if (s[64] != sub) y <= d; end
endmodule
