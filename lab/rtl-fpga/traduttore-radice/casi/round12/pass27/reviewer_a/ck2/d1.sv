module icg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module d1(input clka, clkb, rst_n, en, te, input [7:0] d, output logic [7:0] q, r);
  wire g; icg u(clka, en, te, g); logic [1:0] s; wire rn = s[1]; always_ff @(posedge clka or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[0], 1'b1};
  always_ff @(posedge g or negedge rn) if (!rn) q <= 0; else q <= d; always_ff @(posedge clkb) r <= q;
endmodule
