module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @(posedge clk) v0 <= !en;
logic v1 = 1; initial v1 = 1;
always @* if (!f) v1 = en; else v1 = 0;
logic v2; initial v2 = 1;
always @* if (en) v2 = v1; else v2 = 1;
wire w0 = v2 ^ clk;
wire w1 = v2 ^ v0;
always_ff @(posedge w1) o <= o + 1;
endmodule
