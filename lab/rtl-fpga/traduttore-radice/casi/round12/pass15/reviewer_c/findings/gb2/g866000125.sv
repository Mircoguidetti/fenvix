module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (en) v0 = en & f; else v0 = 0;
logic v1; initial v1 = 1;
always_latch if (clk) v1 = a[0];
logic v2 = 1;
always_comb v2 = en;
wire w0 = v0;
always_ff @(posedge clk or negedge w0) if (!w0) o <= 8'h5; else o <= o + a;
endmodule
