// a bench that uses a type of the chip's package (tipi_pk::p8), as benches of real chips do
module tb;
  reg clk = 0;
  tipi_pk::p8 a = 8'h05;
  tipi_pk::p8 qa;
  tipi dut(.clk(clk), .a(a), .qa(qa));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_tipi_pk: qa %h", qa);
    $finish;
  end
endmodule
