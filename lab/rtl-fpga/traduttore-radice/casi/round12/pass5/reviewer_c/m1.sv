module m1(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [2:0] o);
  wire [4:0] w = q;
  always_ff @(posedge clk)
    for (int i = 0, j = k; i < 5; i = i + 1) begin q[i] <= i == 0 ? d[0] : w[i-1]; o <= j[2:0]; j = j + 1; end
endmodule
