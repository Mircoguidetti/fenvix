module s02(input clk, input [23:0] x, input [7:0] a, b, output logic [7:0] r, g, bb, output logic [3:0] n [6], output logic [7:0] s, t);
 always_comb begin {>>{r, g, bb}} = x; end
 always_comb begin {<<4{n[0], n[1], n[2], n[3], n[4], n[5]}} = x; end
 always_ff @(posedge clk) begin s = a; t = b; {s, t} = {t, s}; if (a[0]) {s[3:0], t[7:4]} = {t[7:4], s[3:0]}; end
endmodule
