module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always @* if (en) v0 = a[0]; else v0 = f;
logic v1; initial v1 = 1;
always @* if (en) v1 = f; else v1 = f;
logic v2 = 1; initial v2 = 1;
always_latch if (!clk) v2 = v1;
wire w0 = v0 | v0;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
