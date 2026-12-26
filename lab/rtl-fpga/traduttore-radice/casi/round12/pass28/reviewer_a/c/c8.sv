//C clk=2
module sub(input clk, input logic [3:0] en = 4'd9, output logic [7:0] q); assign q = en; endmodule
module c8(input clk, input [7:0] a, output [7:0] y, z, w, output logic [3:0] m [2]);
 logic [3:0] r; always_ff @(posedge clk) r <= a; sub s1(.clk(clk), .en(r), .q(z)); 
 always_ff @(posedge clk) m[a[0]] <= a; sub s2(.clk(clk), .en(m[1]), .q(w)); sub s3(.clk, .en(4'(a)), .q(y));
endmodule
