module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = en;
logic v1 = 1;
always_latch if (!clk) v1 = en;
logic v2; initial v2 = 1;
always_latch if (!en) v2 = !en;
wire w0 = v2 ^ v0;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
