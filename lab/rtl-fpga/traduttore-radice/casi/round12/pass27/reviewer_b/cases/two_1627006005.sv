//C clk=4@0,ck=6@2 rst_n
module H1 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st = 5; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= d ^ cfg; mem[st[1:0]] <= d; end
  assign hold = d[2] & rn;
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
interface I2 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m, import push, import look); modport t(input q, p, output v, d);
  task automatic push(input logic [7:0] x); m[p] = x; p = p + K[1:0]; endtask
  function automatic logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I2_s(I2.s z, input logic e, output logic [7:0] y);
  always_ff @(posedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd154; z.p = 0; for (int j = 0; j < 4; j++) z.m[j] = 8'd3; end
    else begin if (z.v & e) z.push(z.d); z.q <= z.d + z.q; end
  assign y = z.q ^ z.m[2];
endmodule
module case_1627006005(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [63:0] o, output [2:0] p);
wire [7:0] h1_q0, h1_q1; H1 #(3) h10(.ck(ck), .rn(rst_n), .d((a | b)), .q(h1_q0)); H1 #(2) h11(.ck(ck), .rn(rst_n), .d((b - 8'd160)), .q(h1_q1));
always_ff @(posedge h10.st[0]) if (!en) h10.cfg <= (h11.hold ? h11.bg.x : h1_q0);

wire [7:0] i2_y; I2 #(2) i2(.ck(h10.st[0]), .rn(rst_n)); I2_s i2_m(.z(i2), .e(h10.mem[1][6]), .y(i2_y));
assign i2.v = f; assign i2.d = (h11.bg.x + a);
logic [7:0] q3; always_ff @(posedge h10.st[0] or negedge rst_n) if (!rst_n) q3 <= 8'd11; else q3 <= (q3 ^ h1_q1);
assign o = {h10.mem[1], q3, h1_q1, h1_q0, i2_y, h11.bg.x, i2.q, h10.st}; assign p = {1'b0, h11.hold, i2.p[0]};
endmodule
