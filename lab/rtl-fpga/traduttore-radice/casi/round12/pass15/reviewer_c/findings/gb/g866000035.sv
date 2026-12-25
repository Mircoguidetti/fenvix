module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_ff @(posedge clk) v0 <= f;
logic v1; initial v1 = 1;
always @* v1 = v0;
wire w0 = ~v0 & ~clk;
wire w1 = v0;
always_ff @(posedge clk or negedge w1) if (!w1) o <= 8'h5; else o <= o + a;
endmodule
