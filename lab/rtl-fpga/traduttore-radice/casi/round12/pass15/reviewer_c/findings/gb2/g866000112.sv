module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* if (!f) v0 = en & f; else v0 = f;
logic v1; initial v1 = 1;
always @* v1 = f;
wire w0 = ~v0;
wire w1 = w0 & w0;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
