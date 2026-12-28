module t(input clk, input [23:0][7:0] d, input [31:0] p, q, output reg [23:0][7:0] s, output less);
  logic [23:0][7:0] v; reg [31:0] pp, qq;
  always_comb begin logic [7:0] x; v = d;
    for (int i = 0; i < 24; i++) for (int j = 0; j < 23; j++) if (v[j] > v[j+1]) begin x = v[j]; v[j] = v[j+1]; v[j+1] = x; end end
  always_ff @(posedge clk) begin s <= v; pp <= p; qq <= q; end
  assign less = pp + 32'h12345678 < qq;
endmodule
