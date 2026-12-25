module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @(posedge clk) v0 <= f;
logic v1; initial v1 = 1;
always_latch if (!clk) v1 = !en;
logic v2; initial v2 = 0;
always_latch if (en) v2 = a[0];
wire w0 = v0 & clk;
wire w1 = v1 ^ v0;
always_ff @(posedge clk or posedge w0) if (w0) o <= 8'h5; else o <= o + a;
endmodule
