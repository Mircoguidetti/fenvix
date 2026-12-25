module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0; initial v0 = 0;
always @(posedge clk) v0 <= en;
logic v1 = 0;
always_comb v1 = a[0];
wire w0 = v0 ^ !en;
always_ff @(negedge w0) o <= o + 1;
endmodule
