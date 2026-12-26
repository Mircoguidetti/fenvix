//C clk=2,cc=6@1
module b10(input clk, input cc, input [7:0] a, output logic [7:0] o);
 assert property (@(posedge clk) cc |-> 1);
 always_ff @(posedge clk) o <= $rose(cc) ? a : o;
endmodule
