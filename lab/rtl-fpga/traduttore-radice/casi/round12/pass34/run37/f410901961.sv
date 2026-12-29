module case_410901961(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always_comb v0 = !en;
logic v1 = 1; initial v1 = 1;
always @* if (en) v1 = v0; else v1 = 1;
logic v2 = 0; initial v2 = 1;
always @* if (!f) v2 = en & f; else v2 = 0;
wire w0 = ~v1;
wire w1 = v2;
always_ff @(posedge clk or negedge w1) if (!w1) o <= 8'h5; else o <= o + a;
endmodule
