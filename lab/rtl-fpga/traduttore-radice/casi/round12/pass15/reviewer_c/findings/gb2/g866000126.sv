module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @(posedge clk) v0 <= !en;
logic v1 = 0;
always @* if (!f) v1 = v0; else v1 = f;
logic v2 = 1; initial v2 = 1;
always @(posedge clk) v2 <= !en;
wire w0 = v1 ^ en;
wire w1 = v2 ^ v1;
always_ff @(posedge w0) o <= o + 1;
endmodule
