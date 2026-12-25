module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_latch if (en) v0 = a[0];
logic v1 = 1; initial v1 = 1;
always @* if (en) v1 = a[0]; else v1 = 0;
wire w0 = ~v1 & ~v1;
always_ff @(posedge w0) o <= o + 1;
endmodule
