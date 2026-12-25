module tb;
  logic clk = 0;
  logic [3:0] d = 4'd1;
  wire [3:0] o [0:10];
  integer n [0:10];
  tmz dut(clk, d, o[0], o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9], o[10]);
  for (genvar i = 0; i < 11; i = i + 1) begin : g
    initial begin n[i] = 0; $display("0 o%0d %0d", i, o[i]); end    // before the chip's `initial` blocks
    always @(o[i]) n[i] = n[i] + 1;
  end
  always #5 clk = ~clk;
  initial begin
    #1 $display("tb_tmz: at 1 changes %0d %0d %0d %0d %0d, %0d %0d %0d %0d %0d %0d", n[0], n[1], n[2], n[3], n[4], n[5],
                n[6], n[7], n[8], n[9], n[10]);
    $display("values %0d %0d %0d %0d %0d, %0d %0d %0d %0d %0d %0d", o[0], o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8],
             o[9], o[10]);
    #21 $display("at 22 values %0d %0d %0d %0d %0d, %0d %0d %0d %0d %0d %0d", o[0], o[1], o[2], o[3], o[4], o[5], o[6],
                 o[7], o[8], o[9], o[10]);
    $finish;
  end
endmodule
