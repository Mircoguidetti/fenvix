//C clk=2,cb=6@1
module q3(input clk, input cb, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [7:0] o, p);
 logic [7:0] m [8]; always_ff @(posedge clk) if (en && i < 4) m[i] <= a; always_ff @(posedge cb) if (e2 && j >= 4) m[j] <= b; assign o = m[i], p = m[j];
endmodule
