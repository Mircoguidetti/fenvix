module y2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_comb o = (d == (en ? 8'hxx : 8'h00)) ? 8'h55 : d;
endmodule
