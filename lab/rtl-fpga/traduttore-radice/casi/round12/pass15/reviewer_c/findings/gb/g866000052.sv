module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!f) v0 = en;
logic v1 = 1;
always_ff @(posedge clk) v1 <= en & f;
logic v2 = 1;
always_ff @(posedge clk) v2 <= v1;
wire w0 = v0 ^ v0;
wire w1 = w0 | clk;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
