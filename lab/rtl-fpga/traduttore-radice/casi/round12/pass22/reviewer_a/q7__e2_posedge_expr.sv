// e2 posedge expr
module t(input clk, input [7:0] a, output logic [7:0] g, h); wire x = a[1] & a[0]; always @(posedge (a[0] & a[1])) g <= g + 1; always @(posedge x) h <= h + 1; endmodule
