//C clk=2,cc=6@1
module b11(input clk, input [1:0] cc, input [7:0] a, output logic [7:0] o);
 always_ff @(posedge clk) o <= o + a;
endmodule
