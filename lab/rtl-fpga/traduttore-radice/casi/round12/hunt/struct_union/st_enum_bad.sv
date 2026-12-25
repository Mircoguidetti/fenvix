module st_enum_bad(input clk, input [2:0] d, output logic [2:0] n, p);
  typedef enum logic [2:0] {A = 3'd1, B = 3'd4, C = 3'd2} e;
  assign n = e'(d).next(); assign p = e'(d).prev();
endmodule
