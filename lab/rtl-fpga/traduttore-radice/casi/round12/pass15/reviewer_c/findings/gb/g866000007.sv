module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_latch if (!en) v0 = f;
logic v1 = 1;
always_latch if (clk) v1 = !en;
logic v2 = 1;
always_ff @(posedge clk) v2 <= v1;
wire w0 = v0 & !clk;
wire w1 = v2 ^ clk;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
