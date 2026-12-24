module v_enumnext(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
typedef enum logic [1:0] {A0, A1, A2} st; st s;
always @(posedge clk) begin if (a) s <= s.next(); q <= s; p <= (s == s.last()); end
endmodule
