module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @(posedge clk) v0 <= !en;
logic v1; initial v1 = 1;
always @* if (!f) v1 = f; else v1 = f;
wire w0 = v0 ^ en;
wire w1 = v1 | clk;
always_ff @(posedge clk or negedge v0) if (!v0) o <= 8'h5; else o <= o + a;
endmodule
