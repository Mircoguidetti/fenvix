//C clk=8@3,en=2@0
module i11(input clk, en, f, input [7:0] a, output logic [7:0] q, output [7:0] y);
assign q = en ? a : ~a; logic [7:0] m [4]; always_ff @(posedge clk) m[a[1:0]] <= q; assign y = m[a[3:2]]; always @(posedge en) $display("%d", a); 
endmodule
