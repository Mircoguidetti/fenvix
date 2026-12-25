// registers that are the same but with reset, enable, and different ways to write the same thing
module z2(input clk, input rst_n, input en, input [5:0] a, b, output logic [5:0] y, z, w, v);
  logic [5:0] p, q, r, s, t, u;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (en) p <= a + b;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else if (en) q <= b + a;
  always_ff @(posedge clk) begin r <= en ? a : r; if (en) s <= a; t <= p; u <= q; end
  assign y = p / q; assign z = r / s; assign w = t / u; assign v = {t[5:3], u[2:0]} / p;
endmodule
