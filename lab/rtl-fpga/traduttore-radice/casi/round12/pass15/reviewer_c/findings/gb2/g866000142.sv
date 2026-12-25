module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (!f) v0 = en & f; else v0 = f;
logic v1 = 1;
always_latch if (en) v1 = !en;
logic v2 = 1; initial v2 = 1;
always_latch if (!clk) v2 = f;
wire w0 = v2 | v1;
wire w1 = ~v2;
always_ff @(posedge clk or negedge w1) if (!w1) o <= 8'h5; else o <= o + a;
endmodule
