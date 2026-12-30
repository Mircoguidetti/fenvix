module c1 (input [7:0] y, output longint z, output logic [7:0] w, output int z2);
  assign z = longint'((y[2:0] - 3'd3));
  assign z2 = int'(y[2:0] - 3'd3);
  always_comb begin w = 0; w[y[2:0] - 3'd3] = 1; end
endmodule
module c2 (input [7:0] y, output logic [7:0] g);
  logic [255:0] w; logic [7:0] v;
  always_comb begin v = 0; v[(y[2:0] - 3'd3)] = y[7]; end
  always_comb begin longint z; w = 0; z = longint'((y[2:0] - 3'd3)); if (z >= -100 && z < 100) w[z[7:0] ^ 8'h80] = y[7]; end assign g = v ^ w[128 +: 8];
endmodule
