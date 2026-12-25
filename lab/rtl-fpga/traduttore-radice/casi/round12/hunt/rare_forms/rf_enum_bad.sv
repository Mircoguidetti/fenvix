module rf_enum_bad(input clk, input [2:0] a, output logic [2:0] q, p);
  typedef enum logic [2:0] {A = 1, B = 3, C = 4} e_t; e_t s; assign s = e_t'(a); assign q = s.next(); assign p = s.prev();
endmodule
