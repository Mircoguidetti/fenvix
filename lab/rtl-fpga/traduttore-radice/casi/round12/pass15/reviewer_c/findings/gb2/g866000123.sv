module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always_latch if (!f) v0 = f;
logic v1 = 1;
always_latch if (!en) v1 = a[0];
wire w0 = v1 ^ v0;
wire w1 = v0;
always_ff @(posedge clk or negedge w0) if (!w0) o <= 8'h5; else o <= o + a;
endmodule
