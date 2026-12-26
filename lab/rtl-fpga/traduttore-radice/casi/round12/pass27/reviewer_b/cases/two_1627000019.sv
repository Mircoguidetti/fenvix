//C clk=2@0 rst_n
interface I1 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m, import push, import look); modport t(input q, p, output v, d);
  task automatic push(input logic [7:0] x); m[p] = x; p = p + K[1:0]; endtask
  function automatic logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I1_s(I1.s z, input logic e, output logic [7:0] y);
  always_ff @(posedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd69; z.p = 0;  end
    else begin if (z.v & e) z.push(z.d); z.q <= z.d + {6'd0, z.p}; end
  assign y = z.m[z.d[1:0]];
endmodule
module case_1627000019(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [0:0] p);
wire [7:0] i1_y [0:2]; I1 #(2) i1[0:2](.ck(clk), .rn(rst_n));
for (genvar g = 0; g < 3; g++) begin : i1_g I1_s m(.z(i1[g]), .e(a[2]), .y(i1_y[g])); assign i1[g].v = a[6]; always_ff @(posedge clk) i1[g].d <= a + 8'(g); end
logic [3:0] t2 [0:2][0:2]; wire [2:0] j3 = b;
always_latch if (en) if (j3 < 3 && i1[2].q[7]) t2[0][j3] = 4'(i1_y[0]);
always_latch if (i1_y[2][0]) if (j3 < 3 && i1[2].q[7]) t2[1][j3[0]] = 4'(a);
always_latch if (b[7]) if (j3 < 3 && i1[2].q[7]) t2[2][j3] = 4'((i1_y[1] + i1_y[1]));
wire [7:0] w4 = {t2[1][0], t2[2][0]};
wire [7:0] w5 = {4'd0, t2[1][en]};
logic [7:0] q6; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 8'd108; else q6 <= i1_y[0];
assign o = {i1[2].q, w4, i1_y[2], w5, i1_y[1], q6, i1_y[0], i1_g[1].m.y}; assign p = {1'b0};
endmodule
