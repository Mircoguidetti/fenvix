module m02(input clk, input [1:0] c, input [1:0][7:0] a, b, output logic [7:0] y0, y1, y2, y3);
 wire [1:0] on = 0;
 always_ff @(posedge clk) y0 <= (c[0] ? a[c[1]] : a[c[1]]) / a[c[1]];
 always_ff @(posedge clk) y1 <= (a[c[0]] | (b[1] & 8'd0)) / a[c[0]];
 always_ff @(posedge clk) y2 <= (a[c[0]] + 8'(on)) / a[c[0]];
 always_ff @(posedge clk) y3 <= a[c[0] ^ on[0]] / a[c[0]];
endmodule
