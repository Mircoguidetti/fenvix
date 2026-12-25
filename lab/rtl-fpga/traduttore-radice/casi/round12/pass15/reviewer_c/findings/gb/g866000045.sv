module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* if (!f) v0 = en & f; else v0 = 0;
wire w0 = v0 | en;
wire w1 = ~w0;
always_ff @(posedge w0) o <= o + 1;
endmodule
