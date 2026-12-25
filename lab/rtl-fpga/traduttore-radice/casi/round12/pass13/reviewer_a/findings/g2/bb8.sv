module bb8(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 struct packed { logic [3:0] r; logic [3:0] i;} s; logic [31:0] m [0:3];
 always_ff @(posedge clk) begin s <= d; m[s.i] <= d; m[s.r[2:1]] <= 3; y <= m[a[1:0]]; end
endmodule
