module drv(inout [7:0] b, input oe, input [7:0] d); assign b = oe ? d : 8'bz; endmodule
module t(input clk, input [2:0] g, input [7:0] x, y, z, output logic [7:0] q, output [7:0] w);
  wire [7:0] bus; drv a(bus, g == 1, x); drv b(bus, g == 2, y); drv c(bus, g[2], z); pullup(bus[0]); assign w = bus; always_ff @(posedge clk) q <= bus ^ q;
endmodule
