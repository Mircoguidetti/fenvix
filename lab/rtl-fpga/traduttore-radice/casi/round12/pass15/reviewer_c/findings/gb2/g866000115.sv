module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* v0 = en;
logic v1 = 0; initial v1 = 1;
always @* if (!f) v1 = en & f; else v1 = f;
wire w0 = v0;
wire w1 = v0 ^ v1;
always_ff @(posedge w0) o <= o + 1;
endmodule
