module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!clk) v0 = a[0];
logic v1 = 0;
always @* if (en) v1 = en; else v1 = f;
wire w0 = v1;
always_ff @(negedge w0) o <= o + 1;
endmodule
