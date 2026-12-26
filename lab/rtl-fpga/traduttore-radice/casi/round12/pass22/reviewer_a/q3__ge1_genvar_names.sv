// ge1 genvar names
module t(input [7:0] a, output [7:0] g, h); genvar i; for (i = 7; i >= 0; i = i - 1) begin : l wire x = a[i]; if (i == 7) assign g[i] = x; else assign g[i] = l[i + 1].x ^ x; end assign h = a ^ {1'b0, a[7:1]}; endmodule
