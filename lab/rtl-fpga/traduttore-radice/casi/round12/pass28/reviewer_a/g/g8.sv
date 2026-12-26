//C clk=2
module g8(input clk, input [15:0] a, output logic [7:0] y, z, w, u);
 logic [7:0] m [2]; assign m[0] = a, m[1] = a >> 8; union packed {logic [7:0] b; struct packed {logic [3:0] h, l;} s;} q; assign q.b = a;
 assign y = m[a[0]][5 +: 5]; assign z = q.s.l[2 +: 4]; assign w = q.b[7 +: 2]; assign u = {q.s}[6 +: 2];
endmodule
