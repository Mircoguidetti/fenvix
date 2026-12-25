module y5(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] Vdly__q, q__Vdly, output logic [7:0] o, p);
  logic [7:0] Vdly__q_m [4], q__Vdly_m [4]; logic [7:0] t;
  // two processes write the same register: the last one wins, and Verilator says which
  always_ff @(posedge clk) begin Vdly__q <= d; q__Vdly_m[k] <= d; t = d + q__Vdly; end
  always_ff @(posedge clk) begin if (h) Vdly__q <= q__Vdly; if (h) q__Vdly_m[~k] <= Vdly__q; q__Vdly <= Vdly__q + t; end
  always_ff @(posedge clk) begin Vdly__q_m[k] <= q__Vdly; o <= Vdly__q_m[k] ^ t; end
  always_ff @(posedge clk) if (h) Vdly__q_m[k] <= d;
  assign p = Vdly__q_m[0] ^ q__Vdly_m[1];
endmodule
