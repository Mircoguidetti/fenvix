module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always_latch if (!clk) v0 = f;
logic v1 = 1;
always_comb v1 = en & f;
wire w0 = ~v1;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
