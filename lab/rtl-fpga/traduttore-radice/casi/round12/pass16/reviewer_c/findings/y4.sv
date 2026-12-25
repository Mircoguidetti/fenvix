module y4(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 localparam Z = 1'bz; always_comb o = (d[0] === Z) ? 8'h55 : d;
endmodule
