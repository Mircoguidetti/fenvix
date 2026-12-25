module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* v0 = f;
logic v1 = 1; initial v1 = 1;
always @* v1 = en & f;
logic v2 = 1; initial v2 = 1;
always @(posedge clk) v2 <= !en;
wire w0 = v0 | v1;
wire w1 = ~v0 & ~!clk;
always_ff @(posedge w0) o <= o + 1;
endmodule
