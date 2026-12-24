module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  cb dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
`ifdef AAA
    $display("tb_cb: AAA defined, q %h", q);
`else
    $display("tb_cb: AAA not defined, q %h", q);
`endif
`ifdef BUS_W
    $display("tb_cb: BUS_W defined");
`else
    $display("tb_cb: BUS_W not defined");
`endif
    $finish;
  end
endmodule
