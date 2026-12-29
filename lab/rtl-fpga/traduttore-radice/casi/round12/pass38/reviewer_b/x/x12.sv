
module x12(input clk, input rst, input [7:0] a, b, input [3:0][7:0] v, input [1:0] i, j, input e, output logic [7:0] q, output logic [31:0] r);
enum logic [2:0] {A = 1, B = 2, C = 4} s; always_ff @(posedge clk) if (rst) s <= A; else unique case (s) A: s <= B; B: if (e) s <= C; C: s <= A; endcase assign q = s; assign r = {s.name() == "B"};
endmodule
