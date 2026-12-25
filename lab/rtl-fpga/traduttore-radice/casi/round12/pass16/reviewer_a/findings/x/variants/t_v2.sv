module t_v2(input clk, input [15:0] a, b, input en, output logic [15:0] o); logic [15:0] v; initial v = 16'h1234; always @* v = a & ~a; always_ff @(posedge clk) o <= v + b; endmodule
