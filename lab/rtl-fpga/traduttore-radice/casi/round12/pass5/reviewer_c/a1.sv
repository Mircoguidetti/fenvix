module a1(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [2:0] o);
  int i, j;
  always_ff @(posedge clk) begin
    q[0] <= d[0];
    for (i = 0, j = k; i < 4; i = i + 1) begin q[i+1] <= q[i]; j = j + 1; end
    o <= j[2:0];
  end
endmodule
