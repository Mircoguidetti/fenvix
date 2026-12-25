module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!en) v0 = f;
logic v1 = 1;
always_latch if (!en) v1 = v0;
wire w0 = v0 ^ en;
wire w1 = w0 ^ w0;
always_ff @(posedge w1) o <= o + 1;
endmodule
