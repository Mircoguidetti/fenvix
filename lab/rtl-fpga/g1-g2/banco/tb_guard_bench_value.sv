`define GB_STR(x) `"x`"
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  gb dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
`ifdef GB_VH
    $display("tb_gb: GB_VH=[%s] q %h", `GB_STR(`GB_VH), q);
`else
    $display("tb_gb: no GB_VH q %h", q);
`endif
    $finish;
  end
endmodule
