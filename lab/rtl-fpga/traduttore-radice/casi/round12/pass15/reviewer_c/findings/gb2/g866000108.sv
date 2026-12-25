module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (en) v0 = a[0]; else v0 = 1;
logic v1 = 0; initial v1 = 1;
always_latch if (!en) v1 = en;
wire w0 = v1 ^ en;
always_ff @(negedge w0) o <= o + 1;
endmodule
