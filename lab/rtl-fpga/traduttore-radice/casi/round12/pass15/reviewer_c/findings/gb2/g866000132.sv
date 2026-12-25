module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always_comb v0 = !en;
logic v1 = 0;
always @* if (!f) v1 = en; else v1 = 1;
wire w0 = ~v1 & ~v0;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
