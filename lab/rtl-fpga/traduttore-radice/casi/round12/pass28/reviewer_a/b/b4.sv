//C clk=2,cc=6@1
module b4(input clk, input cc, input rst_n, input [7:0] a, output logic [7:0] o);
 logic r1, r2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {r1, r2} <= 0; else {r2, r1} <= {r1, 1'b1};
 logic l; always_latch if (!cc) l = r2;
 always_ff @(posedge clk or negedge l) if (!l) o <= 0; else o <= o + a;
endmodule
