//C clk=2,cc=6@1
module b3(input clk, input cc, input en, input [7:0] a, output logic [7:0] o, output logic p);
 logic [7:0] m [4]; logic l;
 always_latch if (!cc) l = en;
 always_ff @(posedge clk) m[a[1:0]] <= a;
 assign o = m[{l, cc}]; assign p = l;
endmodule
