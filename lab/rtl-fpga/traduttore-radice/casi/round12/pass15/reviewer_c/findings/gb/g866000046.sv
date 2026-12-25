module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!en) v0 = !en;
logic v1 = 0; initial v1 = 0;
always_latch if (!en) v1 = en;
wire w0 = v1 | en;
wire w1 = ~v0;
always_ff @(posedge w1) o <= o + 1;
endmodule
