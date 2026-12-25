module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @(posedge clk) v0 <= en & f;
logic v1 = 1;
always_latch if (en) v1 = !en;
wire w0 = ~v1 & ~v0;
wire w1 = v0;
always_ff @(negedge w1) o <= o + 1;
endmodule
