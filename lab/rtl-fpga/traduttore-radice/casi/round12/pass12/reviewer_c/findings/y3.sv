module y3(input clk, input [7:0] d, input [1:0] k, input h, output logic [7:0] _q, q_, output logic [7:0] o, p);
  logic [7:0] _q_m [4], q__m [4]; logic [7:0] t;
  // two processes write the same register: the last one wins, and Verilator says which
  always_ff @(posedge clk) begin _q <= d; q__m[k] <= d; t = d + q_; end
  always_ff @(posedge clk) begin if (h) _q <= q_; if (h) q__m[~k] <= _q; q_ <= _q + t; end
  always_ff @(posedge clk) begin _q_m[k] <= q_; o <= _q_m[k] ^ t; end
  always_ff @(posedge clk) if (h) _q_m[k] <= d;
  assign p = _q_m[0] ^ q__m[1];
endmodule
