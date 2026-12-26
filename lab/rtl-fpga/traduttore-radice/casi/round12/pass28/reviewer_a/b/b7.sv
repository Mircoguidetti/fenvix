//C cc=6@1
module b7(input clk, input cc, input [7:0] a, output logic [7:0] o, output logic q);
 always_latch if (cc) q = a[0];
 always_latch if (!q) o = a;
endmodule
