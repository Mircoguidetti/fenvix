module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (en) v0 = !en; else v0 = 1;
logic v1 = 0; initial v1 = 0;
always_latch if (en) v1 = en & f;
logic v2 = 1; initial v2 = 1;
always @* v2 = a[0];
wire w0 = ~v0 & ~!en;
always_ff @(posedge clk or negedge w0) if (!w0) o <= 8'h5; else o <= o + a;
endmodule
