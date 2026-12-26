//C clk=2,en=6@1
module mp5(input clk, input en, input f, input g, input [7:0] a, output logic [7:0] o); wire v0 = (en & f) | (~en & f); logic v1 = 1; always_ff @(posedge clk) v1 <= f; always_ff @(negedge v0 or posedge clk) o <= o + 1; endmodule
