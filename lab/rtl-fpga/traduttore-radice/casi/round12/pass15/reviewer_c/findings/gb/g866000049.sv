module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* v0 = !en;
logic v1; initial v1 = 1;
always @(posedge clk) v1 <= !en;
logic v2 = 1;
always_latch if (!f) v2 = v0;
wire w0 = ~v0 & ~!clk;
wire w1 = v2 ^ w0;
always_ff @(negedge w1) o <= o + 1;
endmodule
