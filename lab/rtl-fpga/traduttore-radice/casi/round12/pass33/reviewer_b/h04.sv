module ff #(parameter W = 1, parameter [W-1:0] R = 0)(input c, r, input [W-1:0] d, output reg [W-1:0] q); initial q = R; always @(posedge c) q <= r ? R : d; endmodule
module t(input c, r, input [7:0] d, output [7:0] y, output [2:0] st, output z); wire [2:0] n; ff #(3, 3'b100) s(c, r, n, st); ff #(8, 8'hA5) p(c, r & st[2], y ^ d, y); assign n = {st[1:0], st[2]}; ff f(c, r, |(y & d), z); endmodule
