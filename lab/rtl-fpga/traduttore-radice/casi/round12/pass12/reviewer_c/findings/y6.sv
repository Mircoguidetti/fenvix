module y6(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] a_0_1, a_0, output logic [7:0] o, p);
  logic [7:0] a_0_1_m [4], a_0_m [4]; logic [7:0] t;
  // two processes write the same register: the last one wins, and Verilator says which
  always_ff @(posedge clk) begin a_0_1 <= d; a_0_m[k] <= d; t = d + a_0; end
  always_ff @(posedge clk) begin if (h) a_0_1 <= a_0; if (h) a_0_m[~k] <= a_0_1; a_0 <= a_0_1 + t; end
  always_ff @(posedge clk) begin a_0_1_m[k] <= a_0; o <= a_0_1_m[k] ^ t; end
  always_ff @(posedge clk) if (h) a_0_1_m[k] <= d;
  assign p = a_0_1_m[0] ^ a_0_m[1];
endmodule
