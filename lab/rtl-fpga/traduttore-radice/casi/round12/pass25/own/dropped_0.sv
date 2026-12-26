module dropped_0(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_ff @(posedge clk) v0 <= f;
logic v1; initial v1 = 1;
always_latch if (en) v1 = !en;
wire w0 = ~v1;
wire w1 = v0 | clk;
always_ff @(negedge w0) o <= o + 1;
endmodule
