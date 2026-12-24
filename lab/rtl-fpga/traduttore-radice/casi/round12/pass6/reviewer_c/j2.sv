module j2(input clk, input [7:0] a, input e, input [1:0] i, output logic [7:0] y, output logic [7:0] z);
  // the same through a second process: written first, read by another wire, read again
  logic [15:0] t; wire [7:0] u = t[15:8] ^ t[7:0];
  always_comb begin t[7:0] = a; y = u; if (e) t[7:0] = ~a; end
  always_comb t[15:8] = a ^ 8'h3;
  always_ff @(posedge clk) z <= t[i*4 +: 8];
endmodule
