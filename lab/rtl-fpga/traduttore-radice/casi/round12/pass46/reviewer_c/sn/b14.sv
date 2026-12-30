module b14(input clk, input [31:0] a, input [1:0] f, output logic [31:0] y); // integer variables, `break` in a while, `repeat`
integer i; reg [31:0] t; always @(posedge clk) begin t = a; repeat (3) t = t ^ (t << 13); i = 0; while (i < 32) begin if (t[i]) break; i = i + 1; end y <= f == 0 ? i : t; end endmodule
