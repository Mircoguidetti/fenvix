module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_latch if (clk) v0 = en;
logic v1; initial v1 = 1;
always_latch if (!f) v1 = v0;
logic v2; initial v2 = 1;
always @(posedge clk) v2 <= v0;
wire w0 = ~v0;
always_ff @(negedge w0) o <= o + 1;
endmodule
