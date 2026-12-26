//C clk=2,cc=4@1
module b13(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic [1:0] m [2]; always_latch if (!cc) m[a[0]] = a[2:1];
 wire e = m[1][0] & cc;
 always_ff @(posedge clk or posedge e) if (e) o <= 0; else o <= o + a;
endmodule
