module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always_latch if (en) v0 = a[0];
wire w0 = v0 & !clk;
wire w1 = ~v0 & ~!en;
always_ff @(negedge w0) o <= o + 1;
endmodule
