module t(input clk, input [7:0] d, input [3:0] n, output logic [7:0] y);
 logic [7:0] st0, st1;                       // the same with two plain registers
 always_ff @(posedge clk) begin
  logic [7:0] c;
  c = d;
  for (int i = 0; i < n; i++) begin c = c + (st1 ^ st0); if (d[i&7]) st1 <= c; end
  st0 <= d; y <= c;
 end
endmodule
