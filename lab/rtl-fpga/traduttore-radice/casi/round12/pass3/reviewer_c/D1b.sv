module D1b(input clk, input [2:0] n, input [7:0] d, output logic [7:0] y);
  logic [7:0] t;
  always @(posedge clk) begin
    t = 0;
    for (int i = 0; i < 8; i++) begin if (i == $sampled(n)) break; t[i] = d[i]; end
    y <= t;
  end
endmodule
