module f1(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_comb begin o = '0; o[a[2:0]] = en; end
endmodule
