module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (en) v0 = !en; else v0 = 1;
logic v1 = 1;
always_latch if (en) v1 = en;
wire w0 = v0 & !clk;
wire w1 = ~v0 & ~w0;
always_ff @(posedge v0) o <= o + 1;
endmodule
