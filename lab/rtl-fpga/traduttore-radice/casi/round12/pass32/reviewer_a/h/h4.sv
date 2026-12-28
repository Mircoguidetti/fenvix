// h4 same but the process starts from two logic signals
module t(input clk, input [1:0] a, b, input [3:0] c, output reg [3:0] n, output reg p); task put(input v); p = v; endtask wire w = a[0] ^ b[0]; wire x = a[1] & b[1]; initial put(1'b1); always @(w or x) begin put(w ^ c[0]); n = c; end endmodule
