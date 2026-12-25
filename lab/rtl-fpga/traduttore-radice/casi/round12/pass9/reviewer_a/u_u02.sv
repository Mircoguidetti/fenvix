module t(input clk, input [64:0] a, b, input cin, c, output logic o, output p);
 wire [64:0] s = {1'b0,a[63:0]} + {1'b0,b[63:0]} + 65'(cin); assign p = s[64] ^ c;
 always @(posedge clk) o <= s[64] & c | ~s[64] & b[64];
endmodule
