//C clk=2,cc=4@1
module n6(input clk, input cc, input [7:0] a, output logic [7:0] o, p);
 task automatic t(output logic x); x = cc ^ a[0]; endtask logic l; always_latch if (a[1]) t(l); always @(posedge l or negedge clk) if (l) p <= 0; else p <= p + 1; assign o = p;
endmodule
