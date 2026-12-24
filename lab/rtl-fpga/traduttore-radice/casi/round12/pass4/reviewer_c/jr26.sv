module jr26(input clk, input z, x, input [7:0] k, j, a, b, c, output logic [15:0] o, output logic [7:0] u);
  logic [7:0] t [0:1]; logic [7:0] r1, r2, dead;
  always_comb begin : B0
    t[0] = 0; t[1] = 1;
    begin : B1
      if (z) t[1] = 0;
      else begin t[0] = a; t[1] = b; if (x) disable B1; end
      if (k + j == 8'd26) begin t[0] = c; disable B0; end
    end
  end
  assign o = {t[1], t[0]};
  always @(posedge clk) begin r1 <= a; r2 <= r1; dead <= a ^ b; end
  assign u = r2 ^ (r1 & 8'h0f);
endmodule
