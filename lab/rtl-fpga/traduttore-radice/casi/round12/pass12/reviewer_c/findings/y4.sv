module y4(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] q__v0, q__v0_1, output logic [7:0] o, p);
  logic [7:0] q__v0_m [4], q__v0_1_m [4]; logic [7:0] t;
  // two processes write the same register: the last one wins, and Verilator says which
  always_ff @(posedge clk) begin q__v0 <= d; q__v0_1_m[k] <= d; t = d + q__v0_1; end
  always_ff @(posedge clk) begin if (h) q__v0 <= q__v0_1; if (h) q__v0_1_m[~k] <= q__v0; q__v0_1 <= q__v0 + t; end
  always_ff @(posedge clk) begin q__v0_m[k] <= q__v0_1; o <= q__v0_m[k] ^ t; end
  always_ff @(posedge clk) if (h) q__v0_m[k] <= d;
  assign p = q__v0_m[0] ^ q__v0_1_m[1];
endmodule
