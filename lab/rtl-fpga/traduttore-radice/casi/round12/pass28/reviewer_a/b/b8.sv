//C clk=2,cc=6@1
module b8(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic [7:0] n = 0; always_ff @(posedge clk) n <= n + 1;
 logic l; always_latch if (n[1]) l = cc;
 always @(l) o = a;
endmodule
