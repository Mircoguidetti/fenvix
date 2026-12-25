module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_latch if (!clk) v0 = f;
logic v1; initial v1 = 1;
always @(posedge clk) v1 <= en & f;
logic v2; initial v2 = 0;
always @* if (!f) v2 = a[0]; else v2 = f;
wire w0 = v0;
always_ff @(negedge v0) o <= o + 1;
endmodule
