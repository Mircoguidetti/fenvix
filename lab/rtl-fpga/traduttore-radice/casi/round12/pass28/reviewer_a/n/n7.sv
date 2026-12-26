//C cc=4@1
module n7(input clk, input cc, input [7:0] a, output logic [7:0] o);
 logic [3:0] d [2]; always_latch if (!cc) d[0] = a[3:0]; always_latch if (cc) d[1] = d[0]; assign o = {d[1], d[0]};
endmodule
