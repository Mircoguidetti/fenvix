module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (!f) v0 = en; else v0 = f;
logic v1 = 1;
always @* if (!f) v1 = en; else v1 = 0;
wire w0 = v1 | v0;
wire w1 = ~w0;
always_ff @(negedge v0) o <= o + 1;
endmodule
