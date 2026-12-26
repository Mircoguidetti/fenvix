// ds3 repeat
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 0; repeat (3) begin if (g[0]) continue; g = g + a; end end assign h = a[0] ? a : 8'(a * 3); endmodule
