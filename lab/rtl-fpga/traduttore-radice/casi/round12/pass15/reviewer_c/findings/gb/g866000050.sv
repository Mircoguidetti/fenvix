module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 0;
always_ff @(posedge clk) v0 <= en;
wire w0 = v0;
always_ff @(posedge clk or negedge w0) if (!w0) o <= 8'h5; else o <= o + a;
endmodule
