//C clk=4@0,ck=6@2 rst_n
interface I3 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m); modport t(input q, p, output v, d);
  task automatic push(input logic [7:0] x); m[p] = x; p = p + K[1:0]; endtask
  function automatic logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I3_s(I3.s z, input logic e, output logic [7:0] y);
  always_ff @(posedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd172; z.p = 0; for (int j = 0; j < 4; j++) z.m[j] = 8'd3; end
    else begin if (z.v & e) begin z.m[z.p] = z.d; z.p = z.p + 1; end z.q <= z.d + {6'd0, z.p}; end
  assign y = z.q ^ z.m[2];
endmodule
module case_1627006018(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [1:0] p);
logic [7:0] f1_n, f1_h, f1_o; logic [7:0] f1_v [0:3];
function automatic logic [7:0] f1_add(input logic [7:0] x, output logic [7:0] was); was = f1_n; f1_n = f1_n + x; return f1_n ^ was; endfunction
task automatic f1_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f1_v[i] <= x; if (x[0]) f1_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(posedge clk) begin : f1_b logic [7:0] w, t; w = (a - b); t = f1_add((b & b), w); if ((en & b[3])) f1_put(2'(b), t, w); f1_o <= w + t;  end
always_ff @(posedge ck) f1_h <= f1_v[2'((b[6] ? b : b))];
logic [7:0] l2a; always_latch if (!rst_n) l2a = 8'd139; else if (en) l2a = (b[3] ? f1_o : f1_n);
wire [7:0] i3_y; I3 #(1) i3(.ck(clk), .rn(rst_n)); I3_s i3_m(.z(i3), .e((en ^ l2a[6])), .y(i3_y));
assign i3.v = l2a[4]; assign i3.d = (f1_v[2] ^ f1_n);
function automatic logic k4_f(input logic x, input logic y); return ~x; endfunction logic k4_l; always_latch if (!clk) k4_l = f1_n[5]; wire k4 = k4_f(clk, k4_l);
logic [7:0] q5; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 8'd52; else q5 <= ((i3.p[0] ^ b[3]) ? b : f1_o);
assign o = {l2a, i3.q, f1_h, q5, f1_n, f1_o, f1_v[2], i3_y}; assign p = {1'b0, i3.p[0]};
endmodule
