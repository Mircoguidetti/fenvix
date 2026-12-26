//C clk=2@0,ck=4@0
module M7(input x, input y, output z); assign z = x | (x & y); endmodule
module case_384560749(input clk, input ck, input f, input [3:0] a, output [11:0] o);
wire w1 = (ck ^ f);
wire w3 = (clk & !clk);
logic [3:0] q2; always @(w3) q2 = q2 + 1;
logic [3:0] q4m [0:1]; logic [3:0] q4; always_ff @(posedge clk) q4m[((clk & clk) | (~clk & clk))] <= a; always_ff @(posedge ck) q4 <= q4m[(clk ^ w1)];
wire w6; M7 w6_i((clk & a[0]), 1'b1, w6);
logic [3:0] q5; always_ff @(negedge w6) q5 <= q5 + 1;
assign o = {q2, q5, q4};
endmodule
