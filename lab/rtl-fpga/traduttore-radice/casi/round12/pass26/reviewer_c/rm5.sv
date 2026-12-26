module sm5(input ck, input w, input [7:0] a, output logic [7:0] q); always_ff @(posedge ck iff w) q <= a; endmodule
module rm5(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] c = 8'h1; assign h = 0; sm5 x(clk, |c[c -: 8], a, q); endmodule
