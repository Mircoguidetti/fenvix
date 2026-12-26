//C clk=2,cc=6@1
module b6(input clk, input cc, input [7:0] a, output logic [7:0] o);
 struct packed {logic [1:0] k; logic v;} t; assign t = '{k: {cc, clk}, v: a[0]};
 logic l; always_latch if (!t.k[1]) l = t.v;
 wire g = t.k[1] & l;
 always_ff @(negedge g) o <= o + a;
endmodule
