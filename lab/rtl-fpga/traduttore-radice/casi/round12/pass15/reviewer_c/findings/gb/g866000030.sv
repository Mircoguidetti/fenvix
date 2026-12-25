module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always @* if (!f) v0 = a[0]; else v0 = 0;
logic v1; initial v1 = 0;
always_latch if (!en) v1 = en & f;
wire w0 = ~v0;
always_ff @(negedge w0) o <= o + 1;
endmodule
