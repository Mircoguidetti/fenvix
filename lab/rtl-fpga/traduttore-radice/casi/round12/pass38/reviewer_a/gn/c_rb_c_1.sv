//C clk=2@0 rn
module c_rb_c_1(input clk, rn, input [15:0] d, input [7:0] a, input [2:0] i, j, input e, f, output [7:0] o0);
logic [7:0] v0;
always @(posedge clk or negedge rn) if (!rn) v0[0+:2] = 3; else v0[0+:2] = (v0[2+:2] & d[12+:2]);
always @(posedge clk or negedge rn) if (!rn) v0[2+:5] = 5; else if (f) v0[2+:5] = (a[2+:5] | a[0+:5]); else v0[2+2'(j)] = (d[4+:1] | a[3+:1]);
always @(posedge clk or negedge rn) if (!rn) v0[7+:1] = 0; else if (f) v0[7+:1] = (v0[4+:1] | v0[6+:1]);
assign o0 = v0;
endmodule
