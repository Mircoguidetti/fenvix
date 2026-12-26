//C clk=2,en=6@1
module pt4(input clk, input en, input f, input [7:0] a, output logic [7:0] o);
logic v0 = 1; initial v0 = 1;
always @* if (!f) v0 = en & f; else v0 = f;
always_ff @(negedge v0) o <= o + 1;
endmodule

