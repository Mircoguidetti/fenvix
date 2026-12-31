module k03(input logic a, b, s, input logic [3:0] d, output logic [3:0] x, y, output logic o);
  wire c = s ? b : a; wire cn = ~c; always_ff @(posedge c) x <= d; always_ff @(posedge cn) y <= x; always_latch if (a & b) o = ^y;
endmodule
