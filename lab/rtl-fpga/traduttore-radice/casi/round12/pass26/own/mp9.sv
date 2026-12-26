//C clk=2,en=6@1
module mp9(input clk, input en, input f, input g, input [7:0] a, output logic [7:0] o); wire v0 = f | (g & en & ~g); logic v1 = 1; always_ff @(posedge clk) v1 <= f; always_ff @(negedge v0 or posedge clk) o <= o + 1; endmodule
