//C clk=2
module u3(input clk, input [7:0] d, output reg [7:0] r);
  always @(posedge clk) begin
    /* verilator unroll_disable */
    for (int i=0;i<8;i++) r[i] <= r[7-i] ^ d[i];
  end
endmodule
