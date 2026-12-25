module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @(posedge clk) v0 <= en;
logic v1; initial v1 = 1;
always_latch if (!clk) v1 = a[0];
wire w0 = ~v1 & ~v1;
wire w1 = v1 | v1;
always_ff @(posedge clk or posedge w1) if (w1) o <= 8'h5; else o <= o + a;
endmodule
