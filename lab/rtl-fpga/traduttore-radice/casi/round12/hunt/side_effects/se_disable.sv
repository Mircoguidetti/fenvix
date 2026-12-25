module se_disable(input clk, input [7:0] a, output logic [7:0] q);
  always_ff @(posedge clk) begin : outer automatic logic [7:0] n = 0;
    for (int i = 0; i < 4; i++) begin : inner if (a[i]) disable inner; n = n + 1; if (a[i + 4]) disable outer; n = n + 16; end q <= n; end
endmodule
