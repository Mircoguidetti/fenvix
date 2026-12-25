module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (!f) v0 = en; else v0 = 0;
logic v1 = 0;
always_latch if (!en) v1 = !en;
wire w0 = v0;
always_ff @(posedge clk or posedge v0) if (v0) o <= 8'h5; else o <= o + a;
endmodule
