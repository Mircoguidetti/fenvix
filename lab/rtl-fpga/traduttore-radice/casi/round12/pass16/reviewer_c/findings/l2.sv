module l2(input clk, input [7:0] d, input en, output logic [7:0] o);
 logic [7:0] y, z;
 always_comb begin z <= d; o = z; end
endmodule
