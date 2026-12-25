module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!clk) v0 = en & f;
logic v1 = 1;
always_comb v1 = en & f;
logic v2 = 0; initial v2 = 1;
always @(posedge clk) v2 <= v0;
wire w0 = v1 ^ en;
always_ff @(posedge w0) o <= o + 1;
endmodule
