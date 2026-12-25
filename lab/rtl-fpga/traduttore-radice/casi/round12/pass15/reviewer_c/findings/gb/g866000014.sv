module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (en) v0 = !en; else v0 = f;
logic v1 = 1;
always_latch if (!clk) v1 = en;
logic v2 = 1; initial v2 = 1;
always_latch if (!f) v2 = a[0];
wire w0 = ~v0 & ~v0;
wire w1 = ~v1 & ~w0;
always_ff @(negedge w1) o <= o + 1;
endmodule
