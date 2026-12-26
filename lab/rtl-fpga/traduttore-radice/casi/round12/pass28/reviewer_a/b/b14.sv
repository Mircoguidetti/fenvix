//C clk=2,cc=4@1
module b14(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic t; always_ff @(posedge cc) t <= ~t;
 logic l; always_latch if (!t) l = 1; 
 always_ff @(posedge l) o <= a;
endmodule
