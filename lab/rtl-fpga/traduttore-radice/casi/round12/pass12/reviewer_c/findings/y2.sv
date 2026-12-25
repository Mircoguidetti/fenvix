module y2(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] q__1, q_1, output logic [7:0] o, p);
  logic [7:0] q__1_m [4], q_1_m [4]; logic [7:0] t;
  // two processes write the same register: the last one wins, and Verilator says which
  always_ff @(posedge clk) begin q__1 <= d; q_1_m[k] <= d; t = d + q_1; end
  always_ff @(posedge clk) begin if (h) q__1 <= q_1; if (h) q_1_m[~k] <= q__1; q_1 <= q__1 + t; end
  always_ff @(posedge clk) begin q__1_m[k] <= q_1; o <= q__1_m[k] ^ t; end
  always_ff @(posedge clk) if (h) q__1_m[k] <= d;
  assign p = q__1_m[0] ^ q_1_m[1];
endmodule
