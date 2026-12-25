module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = !en;
logic v1 = 0;
always_comb v1 = en & f;
wire w0 = ~v1 & ~!en;
wire w1 = v1 ^ w0;
always_ff @(negedge w1) o <= o + 1;
endmodule
