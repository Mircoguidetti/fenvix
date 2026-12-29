module b4(input clk, inout [3:0] io, input oe, input [3:0] d, output logic [3:0] q);
 assign io = oe ? d : 4'bz; always_ff @(posedge clk) q <= io;
endmodule
