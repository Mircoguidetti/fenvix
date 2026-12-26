module sub #(parameter W=4)(input clk, input [W-1:0] a = 4'h9, input en = 1'b1, output logic [W-1:0] q, output logic [W-1:0] k0);
 initial k0 = 0; always_ff @(posedge clk) if(en) begin q<=a; k0<=k0+a; end endmodule
module s4(input clk, input [3:0] x, output [3:0] q0,q1,q2,k0,k1,k2); sub u0(.clk, .q(q0), .k0(k0)); sub u1(.clk, .a(x), .q(q1), .k0(k1)); wire t = &x; sub u2(.clk, .a(~x), .en(t), .q(q2), .k0(k2)); endmodule
