module icg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module d2(input clka, clkb, rst_n, input [7:0] d, output logic [7:0] q, r);
  wire g, h; icg u(clka, 1'b0, 1'b0, g); icg v(clkb, 1'b1, 1'b0, h);
  always_ff @(posedge g or negedge rst_n) if (!rst_n) q <= 0; else q <= d; always_ff @(posedge h) r <= q + d;
endmodule
