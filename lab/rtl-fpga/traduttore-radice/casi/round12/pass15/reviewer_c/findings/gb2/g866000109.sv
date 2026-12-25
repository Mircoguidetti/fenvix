module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0; initial v0 = 0;
always @* v0 = f;
logic v1 = 0;
always_latch if (!f) v1 = a[0];
wire w0 = ~v0 & ~v0;
wire w1 = v1 & !clk;
always_ff @(posedge w0) o <= o + 1;
endmodule
