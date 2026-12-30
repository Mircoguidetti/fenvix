module k02(input clk, rst_n, input [3:0] d, output logic [3:0] q); // enum next, name
typedef enum logic [1:0] {A,B,C,D} e; e s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= A; else s <= s.next(); assign q = s == s.last() ? 4'(s) : d; endmodule
