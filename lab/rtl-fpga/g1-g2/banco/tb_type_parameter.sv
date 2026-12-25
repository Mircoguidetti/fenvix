module typ_mon(input logic [7:0] t, input logic [7:0] u);
  initial #1 $display("mon bits %0d %0d", t, u);
endmodule
`ifndef TYP_P
`define TYP_P
`endif
module tb;
  logic clk = 0; logic [7:0] d = 8'd27, q;
  typ `TYP_P dut(.clk(clk), .d(d), .q(q));
  bind typ typ_mon u_mon(.t($bits(T)), .u($bits(U)));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_typ: q %0d", q); $finish;
  end
endmodule
