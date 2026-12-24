module a2(input clk, input [7:0] d, output logic [4:0] q);
  always_ff @(posedge clk) begin
    q[0] <= d[0];
    /* verilator unroll_disable */
    for (int i = 0; i < 4; i++) q[i+1] <= q[i];
  end
endmodule
