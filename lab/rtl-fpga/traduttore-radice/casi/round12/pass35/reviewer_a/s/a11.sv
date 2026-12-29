module t(input [3:0] a, b, output reg [7:0] y [0:1], output [7:0] z); always_comb begin automatic logic [7:0] p [0:1] = '{a, b}; y = p; if (a > b) y[0:0] = p[1:1]; end assign z = y[0]; endmodule
