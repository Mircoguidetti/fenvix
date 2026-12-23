`timescale 1ns/1ns
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  pa dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  integer n = 0;
`ifdef TB_N
  localparam N = `TB_N;
`else
  localparam N = 20;
`endif
  always @(posedge clk) begin n = n + 1; d <= d + 8'd1; if (n == N) begin $display("tb_pa: %0d cicli, q %h", n, q); $finish; end end
endmodule
