module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_ff @(posedge clk) v0 <= !en;
logic v1 = 1;
always_latch if (clk) v1 = f;
wire w0 = ~v0;
wire w1 = w0 | en;
always_ff @(negedge w1) o <= o + 1;
endmodule
