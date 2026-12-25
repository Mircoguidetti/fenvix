module x9(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_ff @(posedge clk) begin if (en == 1'bx) o <= 0; else o <= d; end
endmodule
