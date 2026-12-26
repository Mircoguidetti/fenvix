// n5 genvar shadow
module t(input [7:0] a, output [7:0] g, h); for (genvar i = 0; i < 2; i++) begin : p wire [3:0] w; for (genvar i = 0; i < 4; i++) begin : q assign w[i] = a[i]; end assign g[4*i +: 4] = w; end assign h = {a[3:0], a[3:0]}; endmodule
