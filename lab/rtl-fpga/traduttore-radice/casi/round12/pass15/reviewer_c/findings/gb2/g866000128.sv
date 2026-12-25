module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!f) v0 = en & f;
logic v1 = 0;
always_latch if (en) v1 = f;
wire w0 = v0 | !en;
wire w1 = ~v0 & ~!en;
always_ff @(posedge clk or posedge w0) if (w0) o <= 8'h5; else o <= o + a;
endmodule
