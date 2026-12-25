module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0; initial v0 = 0;
always_latch if (clk) v0 = a[0];
logic v1 = 1; initial v1 = 1;
always @(posedge clk) v1 <= en & f;
logic v2; initial v2 = 1;
always @* v2 = en;
wire w0 = v0 | !en;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
