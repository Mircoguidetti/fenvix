module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!en) v0 = en & f;
logic v1 = 1; initial v1 = 1;
always @* if (!f) v1 = a[0]; else v1 = f;
wire w0 = v0 | v0;
wire w1 = v1 | en;
always_ff @(negedge w1) o <= o + 1;
endmodule
