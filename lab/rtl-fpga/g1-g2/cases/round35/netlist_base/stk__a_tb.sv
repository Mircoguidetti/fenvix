// one-hot checker bound on the state of the netlist
module onehot_chk(input clk, input rst, input [1:0] st);
  int bad = 0;
  always @(posedge clk) if (!rst && $countones(st) != 1) begin bad++; $display("%0t state not one-hot: %b", $time, st); end
  final $display("one-hot errors %0d", bad);
endmodule
bind stk onehot_chk u_chk(.clk(clk), .rst(rst), .st(state_reg));
module tb; reg clk = 0, rst = 1, go = 0; wire busy, idle;
  stk dut(.clk(clk), .rst(rst), .go(go), .busy(busy), .idle(idle)); always #5 clk = ~clk;
  initial begin #12 rst = 0; #10 go = 1; #20 go = 0; #20 $display("busy %b idle %b", busy, idle); $finish; end
endmodule
