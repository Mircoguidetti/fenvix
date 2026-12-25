module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* if (en) v0 = en; else v0 = 1;
logic v1 = 1;
always_comb v1 = en & f;
wire w0 = ~v1;
always_ff @(posedge w0) o <= o + 1;
endmodule
