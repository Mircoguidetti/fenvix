module x2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_comb o = (d[0] === 1'bx) ? 8'h55 : ($isunknown(d) ? 8'h11 : d);
endmodule
