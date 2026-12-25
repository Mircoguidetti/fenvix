module f2(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] m [4]; always_comb begin m = '{default: 0}; m[a[1:0]] = d; end
 assign o = m[a[5:4]];
endmodule
