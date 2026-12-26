package p95; localparam logic signed [1:0] I95 = 2'sh1; endpackage
interface k95 #(parameter logic [15:0] P = 32'd3)(input c); wire [15:0] o = P; endinterface
module kb(input clk, output [15:0] o); import p95::*; k95 #(.P(-I95)) k(clk); assign o = k.o; endmodule
