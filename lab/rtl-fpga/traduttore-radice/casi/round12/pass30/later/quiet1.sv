module h1(input clk, output [3:0] o); wire w3 = (clk & !clk); logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
module h2(input clk, input ck, output [3:0] o); wire w3 = (clk & !clk); logic [3:0] q2; always @(w3) q2 = q2 + 1; logic [3:0] q3; always_ff @(posedge ck) q3 <= q3+1; assign o = q2 ^ q3; endmodule
module h3(input clk, input a, output [3:0] o); wire w3 = (a & !a); logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
module h4(input clk, input a, output [3:0] o); wire w3 = a & (clk & !clk); logic [3:0] q2; always @(w3) q2 = q2 + 1; assign o = q2; endmodule
module h5(input clk, input f, output [7:0] o); wire w3 = (clk & !clk); logic [3:0] q2; always @(w3) q2 = q2 + 1;logic [3:0] q5; always_ff @(negedge clk) q5 <= q5 + 1; assign o = {q2,q5}; endmodule
