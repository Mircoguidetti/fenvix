module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* v0 = !en;
logic v1; initial v1 = 0;
always @* if (en) v1 = v0; else v1 = 0;
logic v2 = 1;
always @* if (!f) v2 = a[0]; else v2 = 0;
wire w0 = v2 & v0;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
