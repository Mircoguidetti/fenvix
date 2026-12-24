module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  ub dut(.clk(clk), .d(d), .q(q));
  initial begin
`ifdef TB_N
    repeat (`TB_N) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_ub: TB_N defined, q %h", q);
`else
    repeat (5) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_ub: TB_N not defined, q %h", q);
`endif
    $finish;
  end
endmodule
