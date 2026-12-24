module t(input clk, input [7:0] d, input [3:0] n, output logic [7:0] y);
 logic [7:0] st [2];                       // two registers in an array, always used at constant places
 always_ff @(posedge clk) begin
  logic [7:0] c;
  c = d;
  for (int i = 0; i < n; i++) begin c = c + (st[1] ^ st[0]); if (d[i&7]) st[1] <= c; end
  st[0] <= d; y <= c;
 end
endmodule
