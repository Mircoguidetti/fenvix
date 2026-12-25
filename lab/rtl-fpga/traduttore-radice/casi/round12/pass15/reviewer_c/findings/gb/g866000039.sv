module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* if (!f) v0 = a[0]; else v0 = 0;
wire w0 = v0 & en;
wire w1 = v0 ^ v0;
always_ff @(posedge clk or posedge w0) if (w0) o <= 8'h5; else o <= o + a;
endmodule
