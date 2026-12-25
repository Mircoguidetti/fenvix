module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (en) v0 = en;
logic v1; initial v1 = 1;
always @* if (!f) v1 = f; else v1 = 1;
wire w0 = ~v0 & ~!en;
always_ff @(posedge w0) o <= o + 1;
endmodule
