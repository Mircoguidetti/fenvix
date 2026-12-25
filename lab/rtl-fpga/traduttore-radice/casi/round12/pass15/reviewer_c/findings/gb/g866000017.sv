module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (clk) v0 = en & f;
logic v1; initial v1 = 1;
always @* if (en) v1 = en & f; else v1 = 1;
wire w0 = v1;
wire w1 = ~v0 & ~en;
always_ff @(negedge v0) o <= o + 1;
endmodule
