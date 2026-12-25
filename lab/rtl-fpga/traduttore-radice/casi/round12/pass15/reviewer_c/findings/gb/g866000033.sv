module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_ff @(posedge clk) v0 <= en;
logic v1 = 0;
always @* if (!f) v1 = en; else v1 = 0;
logic v2; initial v2 = 1;
always @* if (!f) v2 = !en; else v2 = f;
wire w0 = v1 ^ clk;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
