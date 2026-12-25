module st_enum(input clk, rst, input go, output logic [2:0] o, output logic [2:0] n, p, output isl);
  typedef enum logic [2:0] {A = 3'd1, B = 3'd4, C = 3'd2, D = 3'd7} e; e s;
  always_ff @(posedge clk) if (rst) s <= A; else if (go) s <= s.next(); else if (s == D) s <= s.prev(2);
  assign o = s; assign n = s.next(3); assign p = s.last(); assign isl = s == s.first();
endmodule
