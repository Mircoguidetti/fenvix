//C clk=2
module h06(input clk, input [2:0] r, c, input [3:0] s, input [1:0] f, input [31:0] d, output logic [31:0] o, output logic [7:0] y, output logic [3:0] z);
 typedef struct packed {logic [7:0] a; logic [3:0] b; logic [3:0] c;} e_t; e_t [3:0] m; logic [3:0][7:0] g; 
 always_ff @(posedge clk) begin m[r[1:0]].a[c] <= d[0]; m[0].b[c +: 2] <= d[2:1]; g[f][s] <= d[3]; g[f - 1][s[2:0] -: 2] <= d[5:4]; end
 assign o = g; assign y = m[f].a[s +: 4]; assign z = {m[3].c[c], m[c].b[2:0]};
endmodule
