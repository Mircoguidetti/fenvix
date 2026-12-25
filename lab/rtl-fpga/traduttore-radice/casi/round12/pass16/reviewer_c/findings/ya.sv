module ya(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic g; always_latch if (!clk) g <= en; wire gc = clk & g; always_ff @(posedge gc) o <= d;
endmodule
