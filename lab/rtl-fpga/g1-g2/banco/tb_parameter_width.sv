`ifndef PWD_P
`define PWD_P
`endif
module tb;
  reg clk = 0; reg [15:0] d = 16'd100; wire [15:0] q;
  localparam signed [7:0] OFF8 = -3;
  localparam [7:0] MASK8 = 8'hF0;
  localparam [9:0] MASK10 = 10'h0F0;
  pwd `PWD_P dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin
    #1 $display("tb_pwd: OFFSET %0d %0d bits MASK %0h %0d bits TWICE %0d", dut.OFFSET, $bits(dut.OFFSET), dut.MASK, $bits(dut.MASK), dut.TWICE);
    #41 $display("tb_pwd: q %0d", q); $finish;
  end
endmodule
