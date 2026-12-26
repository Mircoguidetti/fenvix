//C clk=2,cc=6@1
module b5(input clk, input cc, input [7:0] a, output logic [7:0] o);
 function automatic logic f(input logic x); return x ^ cc; endfunction
 logic l; always_latch if (a[0]) l = f(a[1]);
 always_ff @(posedge clk iff l) o <= o + 1;
endmodule
