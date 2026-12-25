module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (en) v0 = en; else v0 = 1;
logic v1 = 1; initial v1 = 1;
always @* v1 = f;
wire w0 = v1 & en;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
