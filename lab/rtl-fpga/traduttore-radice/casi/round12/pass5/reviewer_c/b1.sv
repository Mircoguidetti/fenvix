module b1(input clk, input [7:0] d, input [2:0] k, output logic [4:0] q, output logic [2:0] o);
  always_ff @(posedge clk) begin
    for (int i = 0, j = k; i < 5; i = i + 1) begin q[i] <= i == 0 ? d[0] : q[i-1]; o <= j[2:0]; j = j + 1; end
  end
endmodule
