module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  gst dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
`ifdef GST_A_VH
    $display("tb_gst: A");
`endif
`ifdef GST_LONG
    $display("tb_gst: LONG");
`endif
    $display("tb_gst: q %h", q);
    $finish;
  end
endmodule
