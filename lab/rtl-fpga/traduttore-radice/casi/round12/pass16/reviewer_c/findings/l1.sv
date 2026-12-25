module l1(input clk, input [7:0] d, input en, output logic [7:0] o);
 logic [7:0] y, z;
 always_comb begin z = y; y = d ^ o; end
 always_ff @(posedge clk) if (en) o <= z;
endmodule
