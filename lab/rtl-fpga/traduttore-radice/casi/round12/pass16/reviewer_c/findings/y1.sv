module y1(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 localparam [7:0] NONE = 8'hxx; always_comb o = (d == NONE) ? 8'h55 : d;
endmodule
