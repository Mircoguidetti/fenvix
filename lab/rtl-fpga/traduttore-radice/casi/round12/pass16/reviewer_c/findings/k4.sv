module k4(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] v; initial v = 8'h3; always @* begin v = d; if (a[15:0] == 16'd7) v = d; v = v ^ d; end
 always_ff @(posedge clk) o <= v ^ a[7:0];
endmodule
