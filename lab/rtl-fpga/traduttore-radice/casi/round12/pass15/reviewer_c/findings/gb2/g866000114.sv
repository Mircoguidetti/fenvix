module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always_latch if (en) v0 = en;
logic v1 = 0;
always @* if (!f) v1 = f; else v1 = 0;
logic v2 = 0;
always_ff @(posedge clk) v2 <= v0;
wire w0 = v0 ^ !en;
always_ff @(negedge w0) o <= o + 1;
endmodule
