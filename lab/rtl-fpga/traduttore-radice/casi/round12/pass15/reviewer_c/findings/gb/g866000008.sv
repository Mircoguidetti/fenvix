module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_ff @(posedge clk) v0 <= a[0];
logic v1 = 0; initial v1 = 1;
always_latch if (!f) v1 = !en;
logic v2 = 1;
always_latch if (!clk) v2 = f;
wire w0 = v2;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
