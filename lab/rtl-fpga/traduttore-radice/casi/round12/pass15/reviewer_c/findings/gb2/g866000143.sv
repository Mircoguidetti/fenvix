module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = !en;
logic v1 = 1; initial v1 = 1;
always_latch if (!f) v1 = a[0];
wire w0 = v1 ^ v1;
wire w1 = w0 & v1;
always_ff @(negedge v0) o <= o + 1;
endmodule
