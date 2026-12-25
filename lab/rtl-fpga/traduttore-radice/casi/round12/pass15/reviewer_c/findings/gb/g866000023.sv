module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (en) v0 = f;
logic v1 = 1; initial v1 = 1;
always @* v1 = en;
logic v2 = 0; initial v2 = 1;
always @* if (!f) v2 = en; else v2 = f;
wire w0 = v2;
always_ff @(negedge w0) o <= o + 1;
endmodule
