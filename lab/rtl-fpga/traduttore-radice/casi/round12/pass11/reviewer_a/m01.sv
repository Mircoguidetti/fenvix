module m01(input clk, input c, input [7:0] a, b, output logic [7:0] y0, y1, y2, y3, y4, y5);
 localparam Z = 0; wire [7:0] k = 8'd0; wire on = 1;
 always_ff @(posedge clk) y0 <= (c ? a : a) / a;
 always_ff @(posedge clk) y1 <= (a | (b & 8'd0)) / a;
 always_ff @(posedge clk) y2 <= (a + k) / a;
 always_ff @(posedge clk) y3 <= (on ? a : b) / a;
 always_comb y4 = {a[7:4], a[3:0]} / a;
 always_comb y5 = (a ^ b ^ b) / a;
endmodule
