module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = en;
logic v1; initial v1 = 1;
always_latch if (!f) v1 = a[0];
wire w0 = v1 | v0;
wire w1 = ~v0;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
