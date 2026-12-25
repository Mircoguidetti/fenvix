module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* v0 = en & f;
logic v1; initial v1 = 1;
always_latch if (!f) v1 = en;
wire w0 = v0;
always_ff @(negedge v0) o <= o + 1;
endmodule
