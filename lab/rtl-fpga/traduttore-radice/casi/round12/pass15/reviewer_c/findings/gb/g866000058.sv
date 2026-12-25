module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always_comb v0 = !en;
logic v1; initial v1 = 1;
always @* if (!f) v1 = en & f; else v1 = 1;
wire w0 = ~v0;
wire w1 = ~v0;
always_ff @(posedge v0) o <= o + 1;
endmodule
