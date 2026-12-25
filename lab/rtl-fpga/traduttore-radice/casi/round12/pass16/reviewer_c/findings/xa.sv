module xa(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 enum logic [1:0] {A,B,C} s; always_ff @(posedge clk) if (!rst_n) s <= A; else s <= s.next(); assign o = s;
endmodule
