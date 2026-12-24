module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  md dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_md2: q %h", q);
    $finish;
  end
endmodule
