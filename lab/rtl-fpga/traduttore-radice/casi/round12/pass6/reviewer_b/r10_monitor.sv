module r10_monitor(input clk, input [7:0] a, output [7:0] z, output reg [7:0] y);
 // $countones/onehot on const + display + monitor
 initial $monitor("x %d", y); always @(posedge clk) begin y <= a + 1; if (a == 5) $display("%m %0d", y); end assign z = y; final $display("bye");
endmodule
