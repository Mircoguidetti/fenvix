module b2(input clk, input [7:0] d, output logic [4:0] q);
  always_ff @(posedge clk) begin
    /* verilator unroll_disable */
    for (int i = 0; i < 5; i++) q[i] <= i == 0 ? d[0] : q[i-1];
  end
endmodule
