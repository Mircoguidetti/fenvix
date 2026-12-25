module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* v0 = f;
logic v1 = 1;
always @* if (en) v1 = en & f; else v1 = f;
wire w0 = v0 | !clk;
always_ff @(negedge w0) o <= o + 1;
endmodule
