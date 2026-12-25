module hit(input clk, input [31:0] a, output logic y); logic v; initial v = 1; always @* v = a == 32'hDEADBEEF; always_ff @(posedge clk) y <= v; endmodule
