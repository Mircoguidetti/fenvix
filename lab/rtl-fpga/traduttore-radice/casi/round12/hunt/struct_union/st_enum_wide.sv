module st_enum_wide(input clk, input go, input [1:0] d, output logic [31:0] o);
  typedef enum logic [31:0] {A = 32'h10, B = 32'hdead_beef, C = 32'h7} e; e s = A;
  always_ff @(posedge clk) if (go) s <= s.next(); else case (d) 0: s <= A; 1: s <= B; default: s <= C; endcase
  assign o = s;
endmodule
