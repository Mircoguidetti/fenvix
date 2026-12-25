module rf_enum_methods(input clk, input r, output logic [2:0] q, n, p, output logic [31:0] k);
  typedef enum logic [2:0] {A = 1, B = 3, C = 4, D = 6} e_t; e_t s;
  always_ff @(posedge clk) if (r) s <= A; else s <= s.next(); assign q = s; assign n = s.next(2); assign p = s.prev(); assign k = s.num();
endmodule
