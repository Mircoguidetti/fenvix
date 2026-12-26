//C clk=2
module q2(input clk, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [7:0] o, p);
 logic [7:0] m [8]; always_ff @(posedge clk) if (en && i < 4) m[i] <= a; always_ff @(posedge clk) if (e2 && j >= 3) m[j] <= b; assign o = m[i], p = m[j];
endmodule
