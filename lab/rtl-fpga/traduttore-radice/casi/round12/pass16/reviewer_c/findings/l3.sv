module l3(input clk, input [7:0] d, input en, output logic [7:0] o);
 logic c, q;
 always_comb begin c <= clk & en; end
 always_ff @(posedge c) q <= d[0];
 always_ff @(posedge clk) o <= {7'b0, q};
endmodule
