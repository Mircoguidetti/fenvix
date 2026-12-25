module a3(input clk, input [7:0] a, b, input e, output [7:0] y, output logic [7:0] q); tri [7:0] bus; a3t t0(bus, a, e); a3t t1(bus, b, ~e); assign y = bus; always_ff @(posedge clk) q <= bus + 1; endmodule
module a3t(inout [7:0] p, input [7:0] d, input oe); assign p = oe ? d : 8'bz; endmodule
