module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @* v0 = en;
logic v1 = 0; initial v1 = 1;
always @* v1 = v0;
wire w0 = ~v0;
wire w1 = v0 | !clk;
always_ff @(negedge v0) o <= o + 1;
endmodule
