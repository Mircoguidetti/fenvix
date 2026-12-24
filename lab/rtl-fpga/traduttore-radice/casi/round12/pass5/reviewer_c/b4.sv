module b4(input clk, input [7:0] d, input [7:0] a, output logic [4:0] q);
  int i;
  always_ff @(posedge clk) begin
    i = 0;
    if (a[0]) q[4] <= 0;
    while (i < 5) begin q[i] <= i == 0 ? d[0] : q[i-1]; i = i + 1; end
  end
endmodule
