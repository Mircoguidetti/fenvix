module leaf #(parameter W=4, parameter logic [W-1:0] R='1)(input clk, rst, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) if (rst) q<=R; else q<=d; endmodule
module chk(input clk, input [3:0] q, output logic bad); always_ff @(posedge clk) bad <= $isunknown(q) | ~$onehot0(q); endmodule
module p2(input clk, rst, input [3:0][3:0] d, output [3:0][3:0] q, output [3:0] b, output [3:0] v);
leaf #(.R(4'h9)) u[3:0] (.clk, .rst, .d, .q); bind leaf chk c(.clk, .q(q[3:0]), .bad());
for (genvar i=0;i<4;i++) begin : g case (i) 0,2: assign b[i] = u[i].q[i]; 1: assign b[i] = ^d[i]; default: assign b[i] = g[0].t; endcase wire t = d[i][3]; assign v[i] = u[i].c.bad; end
endmodule
