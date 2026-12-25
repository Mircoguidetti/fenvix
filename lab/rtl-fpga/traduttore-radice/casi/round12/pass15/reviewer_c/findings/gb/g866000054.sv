module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!f) v0 = en;
logic v1 = 1; initial v1 = 1;
always @* v1 = en;
wire w0 = ~v1 & ~en;
always_ff @(posedge v0) o <= o + 1;
endmodule
