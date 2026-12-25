module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0; initial v0 = 0;
always_latch if (clk) v0 = en & f;
logic v1 = 0; initial v1 = 0;
always_latch if (!en) v1 = a[0];
logic v2 = 0;
always_latch if (!clk) v2 = en & f;
wire w0 = v2 ^ !en;
wire w1 = v1;
always_ff @(negedge v0) o <= o + 1;
endmodule
