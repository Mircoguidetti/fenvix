module y8(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic g; always_comb g <= en; always_ff @(posedge clk) o <= d; wire gc = clk & g; logic [7:0] z; always_ff @(posedge gc) z <= d; 
endmodule
