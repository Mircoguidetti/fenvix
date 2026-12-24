//C clk=2@0,ck2=4@1 rn
module case_995200009(input clk, ck2, rn, s, input [7:0] a, b, output [7:0] o0, output [23:0] o1, output [7:0] o2, output [127:0] o3, output [7:0] o4, output [8:0] o5);
logic [23:0] m0;
logic [7:0] q0;
logic [127:0] m1;
logic [7:0] q1;
logic [8:0] m2;
logic [7:0] q2;
for (genvar g=0; g<3; g++) always_latch begin if (s) m0[(g)*8+b[4+:2]*2 +: 2] = 2'(135); end
assign q0 = 8'(m0[(b[1:0])*8+b[6+:2]*2 +: 2]);
always_ff @(negedge clk) begin if (s) m1[(0)*16+b[5+:1]*8 +: 8] = 8'(q0 | a); if (a[0]) m1[(0)*16+b[5+:1]*8 +: 4] = 4'(q0 & q0); if (m1[(0)*16+b[2+:1]*8 +: 8] == 8'(a)) m1[(0)*16+b[0+:1]*8 +: 8] = m1[(0)*16+b[3+:1]*8 +: 8] + 8'(1); end
always_ff @(negedge clk) begin m1[(1)*16+b[6+:1]*8 +: 8] = 8'(q0 >> 2); end
always_ff @(negedge clk) begin if (b[5]) m1[(3)*16+b[3+:1]*8 +: 8] = 8'(q0 >> 3); end
always_ff @(negedge clk) begin m1[(5)*16+b[1+:1]*8 +: 8] = 8'(a >> 1); end
always_ff @(negedge clk) begin if (s) m1[(6)*16+b[7+:1]*8 +: 8] = 8'(a >> 3); end
always_ff @(negedge clk) begin if (a[0]) m1[(7)*16+b[0+:1]*8 +: 8] = 8'(a | a); if (a[0]) m1[(7)*16+b[0+:1]*8 +: 4] = 4'(q0 | b); if (m1[(7)*16+b[0+:1]*8 +: 8] == 8'(a)) m1[(7)*16+b[6+:1]*8 +: 8] = m1[(7)*16+b[6+:1]*8 +: 8] + 8'(1); end
always_ff @(posedge clk) q1 <= q1 + 8'(m1[(b[2+:3])*16+b[4+:1]*8 +: 8]);
for (genvar g=0; g<3; g++) always_ff @(posedge clk) begin if (a[0]) m2[(g)*3+(b[1:0]==3?2'd1:b[1:0])*1 +: 1] <= 1'(q1 ^ q0); if (a[0]) m2[(g)*3+(b[1:0]==3?2'd1:b[1:0])*1 +: 1] <= 1'(q0 >> 1); end
always_ff @(posedge ck2) q2 <= q2 + 8'(m2[(b[1:0])*3+(b[1:0]==3?2'd1:b[1:0])*1 +: 1]);
assign o0 = q0;
assign o1 = m0;
assign o2 = q1;
assign o3 = m1;
assign o4 = q2;
assign o5 = m2;
endmodule
