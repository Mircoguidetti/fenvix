module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* if (!f) v0 = f; else v0 = 0;
wire w0 = v0 | clk;
wire w1 = v0;
always_ff @(negedge w1) o <= o + 1;
endmodule
