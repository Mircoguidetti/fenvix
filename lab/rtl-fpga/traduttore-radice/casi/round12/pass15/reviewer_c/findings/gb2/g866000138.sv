module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 0;
always_latch if (!en) v0 = en;
logic v1 = 1; initial v1 = 1;
always_latch if (en) v1 = en;
logic v2; initial v2 = 1;
always @* if (en) v2 = v1; else v2 = 1;
wire w0 = ~v1 & ~clk;
always_ff @(posedge v0) o <= o + 1;
endmodule
