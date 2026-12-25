module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0; initial v0 = 1;
always @(posedge clk) v0 <= en & f;
logic v1 = 1;
always @* if (!f) v1 = v0; else v1 = f;
wire w0 = ~v0;
wire w1 = ~v1;
always_ff @(posedge clk or negedge w1) if (!w1) o <= 8'h5; else o <= o + a;
endmodule
