module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always_comb v0 = !en;
logic v1 = 1;
always_comb v1 = f;
logic v2 = 1;
always_latch if (!clk) v2 = !en;
wire w0 = v1 ^ v2;
wire w1 = ~v2;
always_ff @(negedge v0) o <= o + 1;
endmodule
