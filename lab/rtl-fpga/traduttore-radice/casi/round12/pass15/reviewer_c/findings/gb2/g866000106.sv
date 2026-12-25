module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!clk) v0 = a[0];
logic v1 = 1;
always @* if (en) v1 = en; else v1 = 0;
wire w0 = v0 & clk;
wire w1 = ~w0;
always_ff @(posedge w1) o <= o + 1;
endmodule
