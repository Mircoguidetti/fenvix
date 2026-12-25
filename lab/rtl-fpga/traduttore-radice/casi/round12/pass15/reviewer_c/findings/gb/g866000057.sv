module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = en;
logic v1 = 1;
always_ff @(posedge clk) v1 <= en & f;
logic v2 = 0; initial v2 = 1;
always @* if (en) v2 = en & f; else v2 = f;
wire w0 = ~v1;
wire w1 = w0 & v2;
always_ff @(negedge w0) o <= o + 1;
endmodule
