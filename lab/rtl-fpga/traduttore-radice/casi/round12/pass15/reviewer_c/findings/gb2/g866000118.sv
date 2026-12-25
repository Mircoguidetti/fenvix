module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always_latch if (!clk) v0 = en & f;
logic v1 = 0; initial v1 = 1;
always @(posedge clk) v1 <= v0;
wire w0 = ~v0 & ~en;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
