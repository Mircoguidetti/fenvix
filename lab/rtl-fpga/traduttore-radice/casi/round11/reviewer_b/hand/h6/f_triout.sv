//C clk=2
module f_triout(input clk, input en, input [7:0] a, output [7:0] y, output z); assign y = en ? a : 8'bz; reg q; always @(posedge clk) q <= a[0]; assign z = q ? 1'bz : a[1]; endmodule
