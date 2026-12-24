module bon_mon(input logic clk, input logic [7:0] x);
  always @(negedge clk) $display("mon x %0d", x);
endmodule
`ifndef EXPR
`define EXPR S2
`endif
module tb;
  logic clk = 0; logic [7:0] d = 8'd4, q;
  bon dut(.clk(clk), .d(d), .q(q));
  bind bon bon_mon u_mon(.clk(clk), .x(`EXPR));
  initial begin repeat (2) begin #5 clk = 1; #5 clk = 0; end $display("tb_bon: q %0d", q); $finish; end
endmodule
