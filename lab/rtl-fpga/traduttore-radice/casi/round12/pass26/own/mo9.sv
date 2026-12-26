//C en=2
module mo9(input en, input f, input g, input [7:0] a, output logic [7:0] o); wire v0 = f | (g & en & ~g); logic v1 = 1; always_ff @(posedge en) v1 <= f; always_ff @(negedge v0) o <= o + 1; endmodule
