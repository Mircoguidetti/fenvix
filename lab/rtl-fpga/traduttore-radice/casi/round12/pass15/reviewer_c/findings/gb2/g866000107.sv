module t(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1;
always @* if (en) v0 = f; else v0 = f;
wire w0 = ~v0 & ~!clk;
always_ff @(posedge v0) o <= o + 1;
endmodule
