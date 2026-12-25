module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (en) v0 = en & f; else v0 = 1;
logic v1; initial v1 = 1;
always @* if (!f) v1 = en & f; else v1 = 1;
logic v2; initial v2 = 1;
always_latch if (en) v2 = f;
wire w0 = v2;
wire w1 = v1;
always_ff @(posedge clk or posedge w1) if (w1) o <= 8'h5; else o <= o + a;
endmodule
